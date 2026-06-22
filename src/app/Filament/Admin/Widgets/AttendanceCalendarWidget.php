<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Attendance;
use Filament\Widgets\Widget;

class AttendanceCalendarWidget extends Widget
{
    protected static string $view = 'filament.admin.widgets.attendance-calendar-widget';

    protected int|string|array $columnSpan = 'full';

    protected function getViewData(): array
    {
        return [
            'attendances' => Attendance::query()
                ->whereMonth('created_at', now()->month)
                ->whereYear('created_at', now()->year)
                ->latest()
                ->get(),
        ];
    }
}