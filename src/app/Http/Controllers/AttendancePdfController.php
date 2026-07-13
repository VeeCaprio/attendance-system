<?php

namespace App\Http\Controllers;

use App\Models\Attendance;
use Barryvdh\DomPDF\Facade\Pdf;

class AttendancePdfController extends Controller
{
    public function index()
    {
        $attendances = Attendance::with([
            'employee',
            'shift',
        ])->latest()->get();

        $pdf = Pdf::loadView(
            'pdf.attendance-report',
            compact('attendances')
        )->setPaper('a4', 'landscape');

        return $pdf->download('laporan-absensi.pdf');
    }
}