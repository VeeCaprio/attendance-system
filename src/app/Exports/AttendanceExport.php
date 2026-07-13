<?php

namespace App\Exports;

use App\Models\Attendance;
use Maatwebsite\Excel\Concerns\FromCollection;
use Maatwebsite\Excel\Concerns\WithHeadings;

class AttendanceExport implements FromCollection, WithHeadings
{
    public function collection()
    {
        return Attendance::with([
            'employee.division',
            'shift',
            'user'
        ])
        ->get()
        ->map(function ($attendance) {

            return [
                'Nama Pegawai' => $attendance->employee?->name ?? '-',

                'Divisi' => $attendance->employee?->division?->name ?? '-',

                'Shift' => $attendance->shift?->name ?? '-',

                'Tanggal' => $attendance->check_in?->format('Y-m-d') ?? '-',

                'Check In' => $attendance->check_in?->format('H:i:s') ?? '-',

                'Check Out' => $attendance->check_out?->format('H:i:s') ?? '-',

                'Status' => $attendance->status,

                'Terlambat' => $attendance->is_late
                    ? 'Ya'
                    : 'Tidak',

                'Durasi Telat' => $attendance->late_duration . ' menit',

                'Durasi Kerja' => $attendance->work_duration . ' menit',
            ];
        });
    }


    public function headings(): array
    {
        return [
            'Nama Pegawai',
            'Divisi',
            'Shift',
            'Tanggal',
            'Check In',
            'Check Out',
            'Status',
            'Terlambat',
            'Durasi Telat',
            'Durasi Kerja',
        ];
    }
}