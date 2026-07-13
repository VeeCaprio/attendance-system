<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use Illuminate\Http\Request;
use Illuminate\Http\JsonResponse;

class AttendanceReportController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $startDate = $request->start_date
            ?? now()->startOfMonth()->format('Y-m-d');

        $endDate = $request->end_date
            ?? now()->endOfMonth()->format('Y-m-d');


        $attendances = Attendance::with([
            'employee.division',
            'shift'
        ])
        ->whereBetween('check_in', [
            $startDate . ' 00:00:00',
            $endDate . ' 23:59:59'
        ])
        ->get();


        return response()->json([

            'success' => true,

            'period' => [
                'start' => $startDate,
                'end' => $endDate,
            ],

            'summary' => [
                'total' => $attendances->count(),

                'hadir' => $attendances
                    ->where('status', 'hadir')
                    ->count(),

                'terlambat' => $attendances
                    ->where('is_late', true)
                    ->count(),

                'izin' => $attendances
                    ->where('status', 'izin')
                    ->count(),

                'sakit' => $attendances
                    ->where('status', 'sakit')
                    ->count(),
            ],

            'data' => $attendances

        ]);
    }
}