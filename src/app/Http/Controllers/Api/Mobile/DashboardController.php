<?php

namespace App\Http\Controllers\Api\Mobile;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\Announcement;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $employee = $user->employee;

        if (!$employee) {
            return response()->json([
                'success' => false,
                'message' => 'Employee tidak ditemukan. Hubungi Admin.',
            ], 404);
        }

        $today = Carbon::today()->format('Y-m-d');
        $todayAttendance = Attendance::where('employee_id', $employee->id)
            ->whereDate('check_in', $today)
            ->first();

        $thisMonthAttendances = Attendance::where('employee_id', $employee->id)
            ->whereMonth('check_in', Carbon::now()->month)
            ->whereYear('check_in', Carbon::now()->year)
            ->get();

        $presentCount = $thisMonthAttendances->where('status', 'hadir')->count();
        $lateCount = $thisMonthAttendances->where('is_late', true)->count();

        $announcements = Announcement::latest()->limit(5)->get();

        return response()->json([
            'success' => true,
            'data' => [
                'employee' => [
                    'id' => $employee->id,
                    'name' => $employee->name,
                    'email' => $employee->email,
                    'division' => $employee->division?->name,
                    'shift' => $employee->shift?->name,
                    'is_active' => $employee->is_active,
                ],
                'today_attendance' => $todayAttendance ? [
                    'id' => $todayAttendance->id,
                    'check_in' => $todayAttendance->check_in,
                    'check_out' => $todayAttendance->check_out,
                    'status' => $todayAttendance->status,
                    'is_late' => $todayAttendance->is_late,
                ] : null,
                'month_stats' => [
                    'present' => $presentCount,
                    'late' => $lateCount,
                    'total' => $thisMonthAttendances->count(),
                ],
                'announcements' => $announcements->map(function ($a) {
                    return [
                        'id' => $a->id,
                        'title' => $a->title,
                        'content' => $a->content,
                        'created_at' => $a->created_at,
                    ];
                }),
            ],
        ]);
    }
}
