<?php

namespace App\Filament\Admin\Pages;

use App\Services\MonthlyRecapService;
use Barryvdh\DomPDF\Facade\Pdf;
use Filament\Pages\Page;
use Symfony\Component\HttpFoundation\StreamedResponse;

class AttendanceReport extends Page
{
    public ?int $month = null;

    public ?int $year = null;

    protected static ?string $navigationIcon = 'heroicon-o-document-chart-bar';

    protected static ?string $navigationLabel = 'Rekap Absensi';

    protected static ?string $navigationGroup = 'ABSENSI';

    protected static ?int $navigationSort = 5;

    protected static string $view = 'filament.admin.pages.attendance-report';

    public function mount(): void
    {
        $this->month = (int) now()->month;
        $this->year = (int) now()->year;
    }

    public function getReportProperty(): array
    {
        return app(MonthlyRecapService::class)->forMonth(
            max(1, min((int) $this->month, 12)),
            (int) ($this->year ?: now()->year),
        );
    }

    public function exportCsv(): StreamedResponse
    {
        $recap = $this->report;
        $fileName = 'rekap-absensi-' . $recap['year'] . '-' . str_pad((string) $recap['month'], 2, '0', STR_PAD_LEFT) . '.csv';

        return response()->streamDownload(function () use ($recap) {
            $handle = fopen('php://output', 'w');

            fputcsv($handle, [
                'Pegawai',
                'Email',
                'Divisi',
                'Shift',
                'Hadir',
                'Hadir Hari Kerja',
                'Terlambat',
                'Cuti (hari)',
                'Izin/Sakit (hari)',
                'Alpha',
                'Menit Terlambat',
                'Menit Kerja',
                'Kehadiran (%)',
            ]);

            foreach ($recap['employees'] as $row) {
                fputcsv($handle, [
                    $row['name'],
                    $row['email'],
                    $row['division'] ?? '-',
                    $row['shift'] ?? '-',
                    $row['present'],
                    $row['present_working_days'],
                    $row['late'],
                    $row['leave'],
                    $row['permission'],
                    $row['absent'],
                    $row['late_minutes'],
                    $row['work_minutes'],
                    $row['attendance_rate'],
                ]);
            }

            fputcsv($handle, [
                'TOTAL',
                '',
                '',
                '',
                $recap['totals']['present'],
                '',
                $recap['totals']['late'],
                $recap['totals']['leave'],
                $recap['totals']['permission'],
                $recap['totals']['absent'],
                $recap['totals']['late_minutes'],
                $recap['totals']['work_minutes'],
                '',
            ]);

            fclose($handle);
        }, $fileName);
    }

    public function exportPdf()
    {
        $recap = $this->report;
        $pdf = Pdf::loadView('pdf.monthly-recap', ['recap' => $recap]);

        return response()->streamDownload(
            fn () => print ($pdf->output()),
            'rekap-absensi-' . $recap['year'] . '-' . str_pad((string) $recap['month'], 2, '0', STR_PAD_LEFT) . '.pdf'
        );
    }
}
