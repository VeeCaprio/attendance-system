<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Employee;
use Filament\Widgets\Widget;

class LateEmployeeWidget extends Widget
{
    protected static string $view = 'filament.admin.widgets.late-employee-widget';

    protected int|string|array $columnSpan = 'full';

   public function getViewData(): array
{
    return [
        'employees' => \App\Models\Employee::query()
            ->with('division')
            ->withCount([
                'attendances as late_count' => fn ($query) =>
                    $query->where('is_late', true)
                        ->whereMonth('created_at', now()->month)
                        ->whereYear('created_at', now()->year),
            ])
            ->orderByDesc('late_count')
            ->limit(3)
            ->get(),
    ];
}
}