<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\Employee;
use App\Models\LeaveRequest;
use App\Models\PermissionRequest;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use App\Http\Resources\EmployeeResource;
use OpenApi\Annotations as OA;

/**
 * @OA\Info(
 *     title="AttendanceSys API",
 *     version="1.0.0",
 *     description="REST API Sistem Absensi Digital"
 * )
 *
 * @OA\Server(
 *     url="https://absensi.test",
 *     description="Local server"
 * )
 */

class ApiCrudController extends Controller
{ 
    public function showLeaveRequest(LeaveRequest $leaveRequest): JsonResponse
{
    return response()->json([
        'success' => true,
        'data' => $leaveRequest->load(['employee', 'user']),
    ]);
}

public function updateLeaveRequest(Request $request, LeaveRequest $leaveRequest): JsonResponse
{
    $data = $request->validate([
        'start_date' => ['nullable', 'date'],
        'end_date' => ['nullable', 'date', 'after_or_equal:start_date'],
        'reason' => ['nullable', 'string'],
        'status' => ['nullable', 'in:pending,approved,rejected'],
    ]);

    $leaveRequest->update($data);

    return response()->json([
        'success' => true,
        'message' => 'Leave request updated',
        'data' => $leaveRequest,
    ]);
}

public function deleteLeaveRequest(LeaveRequest $leaveRequest): JsonResponse
{
    $leaveRequest->delete();

    return response()->json([
        'success' => true,
        'message' => 'Leave request deleted',
    ]);
}
public function showPermissionRequest(PermissionRequest $permissionRequest): JsonResponse
{
    return response()->json([
        'success' => true,
        'data' => $permissionRequest->load(['employee', 'user']),
    ]);
}

public function updatePermissionRequest(Request $request, PermissionRequest $permissionRequest): JsonResponse
{
    $data = $request->validate([
        'type' => ['nullable', 'in:izin,sakit'],
        'date' => ['nullable', 'date'],
        'reason' => ['nullable', 'string'],
        'status' => ['nullable', 'in:pending,approved,rejected'],
    ]);

    $permissionRequest->update($data);

    return response()->json([
        'success' => true,
        'message' => 'Permission request updated',
        'data' => $permissionRequest,
    ]);
}

public function deletePermissionRequest(PermissionRequest $permissionRequest): JsonResponse
{
    $permissionRequest->delete();

    return response()->json([
        'success' => true,
        'message' => 'Permission request deleted',
    ]);
}

    public function showAttendance(Attendance $attendance): JsonResponse
{
    return response()->json([
        'success' => true,
        'data' => $attendance->load(['employee', 'shift', 'user']),
    ]);
}

public function updateAttendance(Request $request, Attendance $attendance): JsonResponse
{
    $data = $request->validate([
        'shift_id' => ['nullable', 'exists:shifts,id'],
        'check_in' => ['nullable', 'date'],
        'check_out' => ['nullable', 'date'],
        'status' => ['nullable', 'string'],
        'is_late' => ['nullable', 'boolean'],
        'late_duration' => ['nullable', 'integer'],
        'work_duration' => ['nullable', 'integer'],
        'notes' => ['nullable', 'string'],
    ]);

    $attendance->update($data);

    return response()->json([
        'success' => true,
        'message' => 'Attendance updated',
        'data' => $attendance,
    ]);
}

public function deleteAttendance(Attendance $attendance): JsonResponse
{
    $attendance->delete();

    return response()->json([
        'success' => true,
        'message' => 'Attendance deleted',
    ]);
}

    public function showEmployee(Employee $employee): JsonResponse
{
    return response()->json([
        'success' => true,
        'data' => $employee->load(['division', 'shift', 'user']),
    ]);
}

public function updateEmployee(Request $request, Employee $employee): JsonResponse
{
    $data = $request->validate([
        'division_id' => ['nullable', 'exists:divisions,id'],
        'shift_id' => ['nullable', 'exists:shifts,id'],
        'name' => ['nullable', 'string', 'max:255'],
        'email' => ['nullable', 'email', 'max:255'],
        'phone' => ['nullable', 'string'],
        'address' => ['nullable', 'string'],
        'is_active' => ['nullable', 'boolean'],
    ]);

    $employee->update($data);

    return response()->json([
        'success' => true,
        'message' => 'Employee updated',
        'data' => $employee,
    ]);
}

public function deleteEmployee(Employee $employee): JsonResponse
{
    $employee->delete();

    return response()->json([
        'success' => true,
        'message' => 'Employee deleted',
    ]);
}

  public function employees(): JsonResponse
{
    return response()->json([
        'success' => true,
        'data' => EmployeeResource::collection(
            Employee::with(['division', 'shift', 'user'])
                ->latest()
                ->get()
        ),
    ]);
}

    public function storeEmployee(Request $request): JsonResponse
    {
        $data = $request->validate([
            'user_id' => ['nullable', 'exists:users,id'],
            'division_id' => ['required', 'exists:divisions,id'],
            'shift_id' => ['required', 'exists:shifts,id'],
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'max:255'],
            'phone' => ['nullable', 'string'],
            'address' => ['nullable', 'string'],
            'join_date' => ['nullable', 'date'],
            'is_active' => ['nullable', 'boolean'],
        ]);

        $employee = Employee::create($data);

        return response()->json([
            'success' => true,
            'message' => 'Employee created',
            'data' => $employee,
        ], 201);
    }

    public function attendances(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => Attendance::with(['employee', 'shift', 'user'])->latest()->get(),
        ]);
    }

    public function storeAttendance(Request $request): JsonResponse
    {
        $data = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'employee_id' => ['required', 'exists:employees,id'],
            'shift_id' => ['nullable', 'exists:shifts,id'],
            'check_in' => ['nullable', 'date'],
            'check_out' => ['nullable', 'date'],
            'status' => ['required', 'string'],
            'notes' => ['nullable', 'string'],
        ]);

        $attendance = Attendance::create([
            ...$data,
            'check_in' => $data['check_in'] ?? now(),
            'is_late' => false,
            'late_duration' => 0,
            'work_duration' => 0,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Attendance created',
            'data' => $attendance,
        ], 201);
    }

    public function leaveRequests(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => LeaveRequest::with(['employee', 'user'])->latest()->get(),
        ]);
    }

    public function storeLeaveRequest(Request $request): JsonResponse
    {
        $data = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'employee_id' => ['required', 'exists:employees,id'],
            'start_date' => ['required', 'date'],
            'end_date' => ['required', 'date', 'after_or_equal:start_date'],
            'reason' => ['required', 'string'],
        ]);

        $leave = LeaveRequest::create([
            ...$data,
            'status' => 'pending',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Leave request created',
            'data' => $leave,
        ], 201);
    }

    public function permissionRequests(): JsonResponse
    {
        return response()->json([
            'success' => true,
            'data' => PermissionRequest::with(['employee', 'user'])->latest()->get(),
        ]);
    }

    public function storePermissionRequest(Request $request): JsonResponse
    {
        $data = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'employee_id' => ['required', 'exists:employees,id'],
            'type' => ['required', 'in:izin,sakit'],
            'date' => ['required', 'date'],
            'reason' => ['required', 'string'],
        ]);

        $permission = PermissionRequest::create([
            ...$data,
            'status' => 'pending',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Permission request created',
            'data' => $permission,
        ], 201);
    }
}

    