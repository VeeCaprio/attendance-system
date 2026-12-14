<?php

namespace App\Http\Controllers;

use App\Models\Announcement;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\LeaveRequest;
use App\Models\PermissionRequest;
use App\Models\Shift;
use Carbon\Carbon;
use Illuminate\Http\Request;

class AttendanceController extends Controller
{
    private function getEmployee(): ?Employee
    {
        return Employee::query()
            ->with(['division', 'shift'])
            ->where('user_id', auth()->id())
            ->orWhere('email', auth()->user()->email)
            ->first();
    }

    private function getShiftTimes(Shift $shift): array
    {
        $now = Carbon::now();
        $start = Carbon::parse($shift->start_time);
        $end = Carbon::parse($shift->end_time);

        if ($end->lt($start)) {
            $end->addDay();
        }

        return [$now, $start, $end];
    }

    public function index()
    {
        $employee = $this->getEmployee();
        $dayName = now()->format('l');

        $shifts = Shift::query()
            ->where(function ($query) use ($dayName) {
                // Shift profesional berlaku setiap hari (day_of_week NULL).
                // Tetap dukung shift lama yang dijadwalkan pada hari tertentu.
                $query->whereNull('day_of_week')
                    ->orWhere('day_of_week', $dayName);
            })
            ->orderBy('start_time')
            ->get();

        $attendances = $employee
            ? Attendance::query()
                ->where('employee_id', $employee->id)
                ->whereDate('created_at', today())
                ->get()
                ->keyBy('shift_id')
            : collect();

        foreach ($shifts as $shift) {
            [$now, $start, $end] = $this->getShiftTimes($shift);

            $attendance = $attendances[$shift->id] ?? null;

            $shift->can_attend = $now->between($start, $end);
            $shift->is_expired = $now->gt($end);
            $shift->is_upcoming = $now->lt($start);
            $shift->time_status = $shift->can_attend
                ? 'active'
                : ($shift->is_expired ? 'expired' : 'upcoming');

            $shift->already_checkin = (bool) $attendance;
            $shift->already_checkout = $attendance && $attendance->check_out;
        }

        $totalShift = $shifts->count();
        $checkedIn = $attendances->count();
        $remaining = max(0, $totalShift - $checkedIn);

        $monthlyAttendance = Attendance::query()
            ->where('employee_id', $employee?->id)
            ->whereMonth('check_in', now()->month)
            ->whereYear('check_in', now()->year)
            ->count();

        $lateCount = Attendance::query()
            ->where('employee_id', $employee?->id)
            ->where('is_late', true)
            ->whereMonth('check_in', now()->month)
            ->whereYear('check_in', now()->year)
            ->count();

        $leaveCount = LeaveRequest::query()
            ->where('employee_id', $employee?->id)
            ->where('status', 'approved')
            ->whereMonth('start_date', now()->month)
            ->whereYear('start_date', now()->year)
            ->count();

        $sickCount = PermissionRequest::query()
            ->where('employee_id', $employee?->id)
            ->where('type', 'sakit')
            ->where('status', 'approved')
            ->whereMonth('date', now()->month)
            ->whereYear('date', now()->year)
            ->count();

        $workingDays = now()->daysInMonth;

        $attendancePercentage = $workingDays > 0
            ? round(($monthlyAttendance / $workingDays) * 100)
            : 0;

        $lastAttendances = Attendance::query()
            ->with('shift')
            ->where('employee_id', $employee?->id)
            ->latest()
            ->limit(7)
            ->get();

        $announcements = Announcement::query()
            ->latest()
            ->limit(3)
            ->get();

        $todayAttendance = Attendance::query()
            ->where('employee_id', $employee?->id)
            ->whereDate('created_at', today())
            ->latest()
            ->first();

        $leaveRequests = LeaveRequest::query()
            ->where('employee_id', $employee?->id)
            ->latest()
            ->limit(3)
            ->get();

        $permissionRequests = PermissionRequest::query()
            ->where('employee_id', $employee?->id)
            ->latest()
            ->limit(3)
            ->get();

        $calendarAttendances = Attendance::query()
            ->where('employee_id', $employee?->id)
            ->whereMonth('created_at', now()->month)
            ->whereYear('created_at', now()->year)
            ->get()
            ->groupBy(fn ($attendance) => $attendance->created_at->day);

        $daysInMonth = now()->daysInMonth;
        $today = now()->day;

        return view('attendance.index', compact(
            'employee',
            'shifts',
            'attendances',
            'totalShift',
            'checkedIn',
            'remaining',
            'monthlyAttendance',
            'attendancePercentage',
            'lateCount',
            'leaveCount',
            'sickCount',
            'announcements',
            'lastAttendances',
            'todayAttendance',
            'leaveRequests',
            'permissionRequests',
            'calendarAttendances',
            'daysInMonth',
            'today',
        ));
    }

    public function checkIn(Request $request)
    {
          $request->validate([
            'shift_id' => ['required', 'exists:shifts,id'],
            'photo' => ['required', 'image', 'max:2048'],
        ]);

        $employee = $this->getEmployee();

        if (! $employee) {
            return back()->with('error', 'Data pegawai tidak ditemukan. Hubungi admin.');
        }

        $shift = Shift::findOrFail($request->shift_id);
        [$now, $start, $end] = $this->getShiftTimes($shift);

        if ($now->lt($start)) {
            return back()->with('error', 'Belum waktunya absen.');
        }

        if ($now->gt($end)) {
            return back()->with('error', 'Waktu absen sudah habis.');
        }

        $already = Attendance::query()
            ->where('employee_id', $employee->id)
            ->where('shift_id', $shift->id)
            ->whereDate('created_at', today())
            ->exists();

        if ($already) {
            return back()->with('error', 'Kamu sudah check-in untuk shift ini.');
        }

        $isLate = $now->gt($start);
        $lateDuration = $isLate ? (int) $start->diffInMinutes($now) : 0;

        $photoPath = null;

        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')->store('attendance-photos', 'public');
        }

        Attendance::create([
            'user_id' => auth()->id(),
            'employee_id' => $employee->id,
            'shift_id' => $shift->id,
            'check_in' => $now,
            'status' => $isLate ? 'terlambat' : 'hadir',
            'is_late' => $isLate,
            'late_duration' => $lateDuration,
            'work_duration' => 0,
            'photo' => $photoPath,
        ]);

        return back()->with(
            'success',
            $isLate
                ? "Check-in berhasil. Terlambat {$lateDuration} menit."
                : 'Check-in berhasil. Tepat waktu.'
        );
    }

    public function checkOut(Request $request)
    {
        $request->validate([
            'shift_id' => ['required', 'exists:shifts,id'],
            'photo' => ['nullable', 'image', 'max:2048'],
        ]);

        $photoPath = null;

        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')->store('attendance-photos', 'public');
        }

        $employee = $this->getEmployee();

        if (! $employee) {
            return back()->with('error', 'Data pegawai tidak ditemukan. Hubungi admin.');
        }

        $attendance = Attendance::query()
            ->where('employee_id', $employee->id)
            ->where('shift_id', $request->shift_id)
            ->whereDate('created_at', today())
            ->first();

        if (! $attendance) {
            return back()->with('error', 'Belum check-in.');
        }

        if ($attendance->check_out) {
            return back()->with('error', 'Sudah check-out.');
        }

        $now = now();
        $workDuration = (int) Carbon::parse($attendance->check_in)->diffInMinutes($now);

        $attendance->update([
            'check_out' => $now,
            'work_duration' => $workDuration,
            'check_out_photo' => $photoPath,
        ]);

        return back()->with('success', "Check-out berhasil. Total kerja: {$workDuration} menit.");
    }

    public function history(Request $request)
    {
        $employee = $this->getEmployee();

        if (! $employee) {
            return view('attendance.history', [
                'attendances' => collect(),
            ]);
        }

        $query = Attendance::query()
            ->where('employee_id', $employee->id)
            ->with('shift')
            ->orderByDesc('created_at');

        if ($request->filled('start_date') && $request->filled('end_date')) {
            $query->whereBetween('created_at', [
                $request->start_date,
                $request->end_date,
            ]);
        }

        $attendances = $query->get();

        return view('attendance.history', compact('attendances'));
    }
}