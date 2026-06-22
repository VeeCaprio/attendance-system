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
                    'icon' => '📍',
                    'url' => url('/admin/attendances/create'),
                ],
                [
                    'label' => 'Ajukan Cuti',
                    'icon' => '💼',
                    'url' => '#',
                ],
                [
                    'label' => 'Riwayat Absensi',
                    'icon' => '📅',
                    'url' => url('/admin/attendances'),
                ],
                [
                    'label' => 'Laporan Absensi',
                    'icon' => '📄',
                    'url' => url('/admin/attendances'),
                ],
            ],
        ];
    }
}