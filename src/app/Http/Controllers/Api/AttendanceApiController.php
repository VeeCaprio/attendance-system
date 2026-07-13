<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\LeaveRequest;
use App\Models\PermissionRequest;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AttendanceApiController extends Controller
{
    public function dashboard(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => [
                'employees' => Employee::count(),
                'attendances_today' => Attendance::whereDate('created_at', today())->count(),
                'late_today' => Attendance::whereDate('created_at', today())->where('is_late', true)->count(),
                'leave_pending' => LeaveRequest::where('status', 'pending')->count(),
                'permission_pending' => PermissionRequest::where('status', 'pending')->count(),
            ],
        ]);
    }

    public function attendances(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => Attendance::with(['employee', 'shift'])
                ->latest()
                ->limit(50)
                ->get(),
        ]);
    }

    public function employees(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => Employee::with(['division', 'shift'])
                ->latest()
                ->get(),
        ]);
    }

    public function storeAttendance(Request $request): JsonResponse
    {
        $validated = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'employee_id' => ['required', 'exists:employees,id'],
            'shift_id' => ['nullable', 'exists:shifts,id'],
            'check_in' => ['nullable', 'date'],
            'check_out' => ['nullable', 'date'],
            'status' => ['required', 'string'],
            'notes' => ['nullable', 'string'],
        ]);

        $attendance = Attendance::create([
            'user_id' => $validated['user_id'],
            'employee_id' => $validated['employee_id'],
            'shift_id' => $validated['shift_id'] ?? null,
            'check_in' => $validated['check_in'] ?? now(),
            'check_out' => $validated['check_out'] ?? null,
            'status' => $validated['status'],
            'is_late' => false,
            'late_duration' => 0,
            'work_duration' => 0,
            'notes' => $validated['notes'] ?? null,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Attendance created successfully',
            'data' => $attendance,
        ], 201);
    }
}