<?php

namespace App\Filament\Admin\Widgets;

use Filament\Widgets\Widget;

class QuickActionWidget extends Widget
{
    protected static string $view = 'filament.admin.widgets.quick-action-widget';

    protected int|string|array $columnSpan = 'full';

    protected function getViewData(): array
    {
        return [
            'actions' => [
                [
                    'label' => 'Absensi Sekarang',
                    'icon' => 'heroicon-o-map-pin',
                    'url' => url('/admin/attendances/create'),
                ],
                [
                    'label' => 'Ajukan Cuti',
                    'icon' => 'heroicon-o-briefcase',
                    'url' => '#',
                ],
                [
                    'label' => 'Riwayat Absensi',
                    'icon' => 'heroicon-o-clock',
                    'url' => url('/admin/attendances'),
                ],
                [
                    'label' => 'Laporan Absensi',
                    'icon' => 'heroicon-o-document-chart-bar',
                    'url' => url('/admin/attendances'),
                ],
            ],
        ];
    }
}