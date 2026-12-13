<?php

namespace App\Services;

use App\Models\Attendance;
use App\Models\Employee;
use App\Models\Holiday;
use App\Models\LeaveRequest;
use App\Models\PermissionRequest;
use Carbon\Carbon;
use Carbon\CarbonPeriod;

class MonthlyRecapService
{
    /**
     * Rekap absensi bulanan per karyawan.
     *
     * Hari kerja dihitung Senin-Jumat dan dikurangi hari libur pada tabel
     * holidays. Absensi, cuti, dan izin yang disetujui dipakai untuk
     * menghitung alpha tanpa menggandakan tanggal yang sama.
     */
    public function forMonth(int $month, int $year): array
    {
        $start = Carbon::create($year, $month, 1)->startOfDay();
        $end = $start->copy()->endOfMonth()->endOfDay();

        $holidayDates = Holiday::query()
            ->whereNotNull('date')
            ->whereBetween('date', [$start->toDateString(), $end->toDateString()])
            ->pluck('date')
            ->map(fn ($date) => $date->toDateString())
            ->all();

        $workingDays = [];
        $cursor = $start->copy();
        while ($cursor->lte($end)) {
            $date = $cursor->toDateString();
            if (! $cursor->isWeekend() && ! in_array($date, $holidayDates, true)) {
                $workingDays[] = $date;
            }
            $cursor->addDay();
        }

        $employees = Employee::query()
            ->with(['division', 'shift'])
            ->where('is_active', true)
            ->orderBy('name')
            ->get();

        $attendances = Attendance::query()
            ->whereBetween('check_in', [$start, $end])
            ->get()
            ->groupBy('employee_id');

        $leaves = LeaveRequest::query()
            ->where('status', 'approved')
            ->whereDate('start_date', '<=', $end->toDateString())
            ->whereDate('end_date', '>=', $start->toDateString())
            ->get()
            ->groupBy('employee_id');

        $permissions = PermissionRequest::query()
            ->where('status', 'approved')
            ->whereBetween('date', [$start->toDateString(), $end->toDateString()])
            ->get()
            ->groupBy('employee_id');

        $rows = [];
        foreach ($employees as $employee) {
            $rowsForEmployee = $attendances->get($employee->id, collect());
            $presentDates = $rowsForEmployee
                ->filter(fn (Attendance $row) => $row->check_in !== null)
                ->map(fn (Attendance $row) => $row->check_in->toDateString())
                ->unique()
                ->values();

            $presentWorkingDates = $presentDates
                ->filter(fn (string $date) => in_array($date, $workingDays, true))
                ->values();

            $lateDates = $rowsForEmployee
                ->filter(fn (Attendance $row) => $row->check_in !== null && (bool) $row->is_late)
                ->map(fn (Attendance $row) => $row->check_in->toDateString())
                ->unique();

            $lateMinutes = (int) $rowsForEmployee->sum('late_duration');
            $workMinutes = (int) $rowsForEmployee->sum('work_duration');

            $leaveDates = collect();
            foreach ($leaves->get($employee->id, collect()) as $leave) {
                $period = CarbonPeriod::create(
                    $leave->start_date->copy()->max($start),
                    $leave->end_date->copy()->min($end),
                );
                foreach ($period as $date) {
                    $leaveDates->push($date->toDateString());
                }
            }
            $leaveDates = $leaveDates
                ->filter(fn (string $date) => in_array($date, $workingDays, true))
                ->unique();

            $permissionDates = $permissions
                ->get($employee->id, collect())
                ->map(fn (PermissionRequest $permission) => $permission->date->toDateString())
                ->filter(fn (string $date) => in_array($date, $workingDays, true))
                ->unique();

            $coveredDates = $presentWorkingDates
                ->merge($leaveDates)
                ->merge($permissionDates)
                ->unique();

            $absent = count(array_diff($workingDays, $coveredDates->all()));
            $rate = count($workingDays) > 0
                ? round((count($presentWorkingDates) / count($workingDays)) * 100, 1)
                : 0.0;

            $rows[] = [
                'employee_id' => $employee->id,
                'name' => $employee->name,
                'email' => $employee->email,
                'division' => $employee->division?->name,
                'shift' => $employee->shift?->name,
                'present' => $presentDates->count(),
                'present_working_days' => $presentWorkingDates->count(),
                'late' => $lateDates->count(),
                'leave' => $leaveDates->count(),
                'permission' => $permissionDates->count(),
                'absent' => $absent,
                'late_minutes' => $lateMinutes,
                'work_minutes' => $workMinutes,
                'attendance_rate' => $rate,
            ];
        }

        $totals = [
            'employees' => count($rows),
            'present' => array_sum(array_column($rows, 'present')),
            'late' => array_sum(array_column($rows, 'late')),
            'leave' => array_sum(array_column($rows, 'leave')),
            'permission' => array_sum(array_column($rows, 'permission')),
            'absent' => array_sum(array_column($rows, 'absent')),
            'late_minutes' => array_sum(array_column($rows, 'late_minutes')),
            'work_minutes' => array_sum(array_column($rows, 'work_minutes')),
        ];

        return [
            'month' => $month,
            'year' => $year,
            'period' => [
                'start' => $start->toDateString(),
                'end' => $end->toDateString(),
            ],
            'working_days' => count($workingDays),
            'holidays' => $holidayDates,
            'employees' => $rows,
            'totals' => $totals,
        ];
    }
}
