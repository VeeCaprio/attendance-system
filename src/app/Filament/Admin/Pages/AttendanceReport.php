<?php

namespace App\Filament\Admin\Pages;

use App\Models\Employee;
use Filament\Pages\Page;
use Symfony\Component\HttpFoundation\StreamedResponse;
use Barryvdh\DomPDF\Facade\Pdf;


class AttendanceReport extends Page
{
    public function exportPdf()
{
    $pdf = Pdf::loadView('pdf.attendance-report', [
        'report' => $this->report,
        'month' => $this->month,
        'year' => $this->year,
    ]);

    return response()->streamDownload(
        fn () => print($pdf->output()),
        'laporan-absensi-' . $this->month . '-' . $this->year . '.pdf'
    );
}

    public ?int $month = null;

public ?int $year = null;

public function mount(): void
{
    $this->month = now()->month;
    $this->year = now()->year;
}

    public function exportCsv(): StreamedResponse
{
    $fileName = 'laporan-absensi-' . now()->format('Y-m-d') . '.csv';

    return response()->streamDownload(function () {
        $handle = fopen('php://output', 'w');

        fputcsv($handle, [
            'Pegawai',
            'Hadir',
            'Terlambat',
            'Cuti',
            'Izin',
            'Sakit',
        ]);

        foreach ($this->report as $employee) {
            fputcsv($handle, [
                $employee->name,
                $employee->hadir_count,
                $employee->terlambat_count,
                $employee->cuti_count,
                $employee->izin_count,
                $employee->sakit_count,
            ]);
        }

        fclose($handle);
    }, $fileName);
}
    protected static ?string $navigationIcon = 'heroicon-o-document-chart-bar';

    protected static ?string $navigationLabel = 'Laporan Absensi';

    protected static ?string $navigationGroup = 'LAPORAN';

    protected static ?int $navigationSort = 1;

    protected static string $view = 'filament.admin.pages.attendance-report';

    public function getReportProperty()
{
    return Employee::query()
        ->withCount([
            'attendances as hadir_count' => fn ($query) => $query
                ->whereMonth('created_at', $this->month)
                ->whereYear('created_at', $this->year)
                ->whereIn('status', ['hadir', 'present']),

            'attendances as terlambat_count' => fn ($query) => $query
                ->whereMonth('created_at', $this->month)
                ->whereYear('created_at', $this->year)
                ->where('status', 'terlambat'),

            'attendances as cuti_count' => fn ($query) => $query
                ->whereMonth('created_at', $this->month)
                ->whereYear('created_at', $this->year)
                ->where('status', 'leave'),

            'attendances as izin_count' => fn ($query) => $query
                ->whereMonth('created_at', $this->month)
                ->whereYear('created_at', $this->year)
                ->where('status', 'izin'),

            'attendances as sakit_count' => fn ($query) => $query
                ->whereMonth('created_at', $this->month)
                ->whereYear('created_at', $this->year)
                ->where('status', 'sakit'),
        ])
        ->get();
}
}