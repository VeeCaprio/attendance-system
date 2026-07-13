<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Attendance;
use Carbon\Carbon;
use Filament\Widgets\ChartWidget;

class AttendanceChart extends ChartWidget
{
    protected static ?string $heading = 'Kehadiran 7 Hari Terakhir';

    protected static ?int $sort = 2;

    protected int|string|array $columnSpan = 'full';


    protected function getData(): array
    {
        $labels = [];
        $hadir = [];
        $telat = [];


        for ($i = 6; $i >= 0; $i--) {

            $date = Carbon::now()->subDays($i);


            $labels[] = $date->format('d M');


            // Hadir tepat waktu
            $hadir[] = Attendance::query()
                ->whereDate('created_at', $date)
                ->where('status', 'hadir')
                ->count();


            // Terlambat
            $telat[] = Attendance::query()
                ->whereDate('created_at', $date)
                ->where('status', 'terlambat')
                ->count();

        }


        return [

            'datasets' => [

                [
                    'label' => 'Hadir Tepat Waktu',
                    'data' => $hadir,
                    'fill' => true,
                    'tension' => 0.4,
                ],

                [
                    'label' => 'Terlambat',
                    'data' => $telat,
                    'fill' => true,
                    'tension' => 0.4,
                ],

            ],


            'labels' => $labels,

        ];
    }


    protected function getType(): string
    {
        return 'line';
    }
}       