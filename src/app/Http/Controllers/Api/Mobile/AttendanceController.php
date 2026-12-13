<?php

namespace App\Http\Controllers\Api\Mobile;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use App\Models\Employee;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Validator;

class AttendanceController extends Controller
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

        $attendances = Attendance::where('employee_id', $employee->id)
            ->with('shift')
            ->latest()
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data' => $attendances->items(),
            'pagination' => [
                'current_page' => $attendances->currentPage(),
                'last_page' => $attendances->lastPage(),
                'total' => $attendances->total(),
            ],
        ]);
    }

    public function today(Request $request)
    {
        $user = $request->user();
        $employee = $user->employee;

        if (!$employee) {
            return response()->json([
                'success' => false,
                'message' => 'Employee tidak ditemukan.',
            ], 404);
        }

        $today = Carbon::today()->format('Y-m-d');
        $attendance = Attendance::where('employee_id', $employee->id)
            ->whereDate('check_in', $today)
            ->with('shift')
            ->first();

        return response()->json([
            'success' => true,
            'data' => $attendance ? [
                'id' => $attendance->id,
                'date' => $attendance->date,
                'check_in' => $attendance->check_in,
                'check_out' => $attendance->check_out,
                'status' => $attendance->status,
                'is_late' => $attendance->is_late,
                'late_duration' => $attendance->late_duration,
                'work_duration' => $attendance->work_duration,
                'shift' => $attendance->shift?->name,
            ] : null,
        ]);
    }

    public function checkIn(Request $request)
    {
        $user = $request->user();
        $employee = $user->employee;

        if (!$employee) {
            return response()->json([
                'success' => false,
                'message' => 'Employee tidak ditemukan.',
            ], 404);
        }

        $today = Carbon::today()->format('Y-m-d');

        // Cek duplikasi check-in
        $existing = Attendance::where('employee_id', $employee->id)
            ->whereDate('check_in', $today)
            ->first();

        if ($existing) {
            return response()->json([
                'success' => false,
                'message' => 'Anda sudah check-in hari ini.',
                'data' => [
                    'check_in' => $existing->check_in,
                    'status' => $existing->status,
                    'is_late' => $existing->is_late,
                ],
            ], 409);
        }

        $shift = $employee->shift;
        $now = Carbon::now();
        $isLate = false;
        $lateDuration = 0;

        if ($shift) {
            $startTime = Carbon::parse($today . ' ' . $shift->start_time);
            $tolerance = $shift->late_tolerance ?? 0;
            $lateLimit = $startTime->copy()->addMinutes($tolerance);

            if ($now > $lateLimit) {
                $isLate = true;
                // Carbon 3 mengembalikan selisih bertanda; hitung dari
                // batas toleransi ke waktu sekarang agar hasilnya positif.
                $lateDuration = (int) $lateLimit->diffInMinutes($now);
            }
        }

        $photoPath = null;
        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')->store('attendances', 'public');
        }

        $attendance = Attendance::create([
            'user_id' => $user->id,
            'employee_id' => $employee->id,
            'shift_id' => $shift?->id,
            'check_in' => $now,
            'status' => 'hadir',
            'is_late' => $isLate,
            'late_duration' => $lateDuration,
            'work_duration' => null,
            'notes' => $request->input('notes'),
            'photo' => $photoPath,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Check-in berhasil',
            'data' => $attendance->fresh(),
        ], 201);
    }

    public function checkOut(Request $request)
    {
        $user = $request->user();
        $employee = $user->employee;

        if (!$employee) {
            return response()->json([
                'success' => false,
                'message' => 'Employee tidak ditemukan.',
            ], 404);
        }

        $today = Carbon::today()->format('Y-m-d');
        $attendance = Attendance::where('employee_id', $employee->id)
            ->whereDate('check_in', $today)
            ->first();

        if (!$attendance) {
            return response()->json([
                'success' => false,
                'message' => 'Anda belum check-in hari ini.',
            ], 400);
        }

        if ($attendance->check_out) {
            return response()->json([
                'success' => false,
                'message' => 'Anda sudah check-out hari ini.',
            ], 409);
        }

        $now = Carbon::now();
        $workDuration = $attendance->check_in
            ? (int) $attendance->check_in->diffInMinutes($now)
            : null;

        $photoPath = $attendance->photo;
        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')->store('attendances', 'public');
        }

        $attendance->update([
            'check_out' => $now,
            'work_duration' => $workDuration,
            'photo' => $photoPath,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Check-out berhasil',
            'data' => $attendance->fresh(),
        ]);
    }

    public function show(Request $request, Attendance $attendance)
    {
        $user = $request->user();
        if ($attendance->employee_id !== $user->employee?->id) {
            return response()->json([
                'success' => false,
                'message' => 'Akses ditolak.',
            ], 403);
        }

        return response()->json([
            'success' => true,
            'data' => $attendance->load('shift'),
        ]);
    }
}
