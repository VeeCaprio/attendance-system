<?php

namespace App\Http\Controllers\Api\Mobile;

use App\Http\Controllers\Controller;
use App\Models\PermissionRequest;
use App\Models\Employee;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class PermissionRequestController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $employee = $user->employee;

        if (!$employee) {
            return response()->json([
                'success' => false,
                'message' => 'Employee tidak ditemukan.',
            ], 404);
        }

        $requests = PermissionRequest::where('employee_id', $employee->id)
            ->latest()
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data' => $requests->items(),
            'pagination' => [
                'current_page' => $requests->currentPage(),
                'last_page' => $requests->lastPage(),
                'total' => $requests->total(),
            ],
        ]);
    }

    public function store(Request $request)
    {
        $user = $request->user();
        $employee = $user->employee;

        if (!$employee) {
            return response()->json([
                'success' => false,
                'message' => 'Employee tidak ditemukan.',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'type' => 'required|in:izin,sakit',
            'date' => 'required|date',
            'reason' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validasi gagal',
                'errors' => $validator->errors(),
            ], 422);
        }

        $permission = PermissionRequest::create([
            'user_id' => $user->id,
            'employee_id' => $employee->id,
            'type' => $request->type,
            'date' => $request->date,
            'reason' => $request->reason,
            'status' => 'pending',
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Pengajuan izin/sakit berhasil dikirim',
            'data' => $permission,
        ], 201);
    }

    public function show(Request $request, PermissionRequest $permissionRequest)
    {
        $user = $request->user();
        if ($permissionRequest->employee_id !== $user->employee?->id) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak.',
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data' => $permissionRequest,
        ]);
    }
}
