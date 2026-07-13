<?php

namespace App\Http\Controllers;

use App\Models\Attendance;
use Barryvdh\DomPDF\Facade\Pdf;
use Illuminate\Http\Request;

class AttendanceReportController extends Controller
{
    public function pdf(Request $request)
    {
        $startDate = $request->start_date 
            ?? now()->startOfMonth()->format('Y-m-d');

        $endDate = $request->end_date
            ?? now()->endOfMonth()->format('Y-m-d');


       $attendances = Attendance::with([
            'employee.division',
            'shift',
            'user'
        ])
        ->whereBetween('check_in', [
            $startDate . ' 00:00:00',
            $endDate . ' 23:59:59'
        ])

        ->get();


        $data = [

            'startDate' => $startDate,

            'endDate' => $endDate,

            'attendances' => $attendances,

            'total' => $attendances->count(),

            'hadir' => $attendances
                ->where('status','hadir')
                ->count(),

            'terlambat' => $attendances
                ->where('is_late',true)
                ->count(),

            'izin' => $attendances
                ->where('status','izin')
                ->count(),

            'sakit' => $attendances
                ->where('status','sakit')
                ->count(),

        ];


        $pdf = Pdf::loadView(
            'pdf.attendance-report',
            $data
        );


        return $pdf->download(
            'attendance-report.pdf'
        );
    }
}