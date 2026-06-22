<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Employee;
use Filament\Widgets\Widget;

class TopEmployeeWidget extends Widget
{
    protected static string $view = 'filament.admin.widgets.top-employee-widget';

    protected int|string|array $columnSpan = 'full';

    public function getViewData(): array
{
    return [
        'employees' => \App\Models\Employee::query()
            ->with('division')
            ->withCount([
                'attendances as attendance_count' => fn ($query) =>
                    $query->whereMonth('created_at', now()->month)
                        ->whereYear('created_at', now()->year),
            ])
            ->orderByDesc('attendance_count')
            ->limit(3)
            ->get(),
    ];
}
}