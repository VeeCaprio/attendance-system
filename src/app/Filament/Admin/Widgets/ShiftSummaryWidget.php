<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Shift;
use Filament\Widgets\Widget;

class ShiftSummaryWidget extends Widget
{
    protected static string $view = 'filament.admin.widgets.shift-summary-widget';

    protected int|string|array $columnSpan = 'full';

    protected function getViewData(): array
    {
        return [
            'shifts' => Shift::withCount('employees')->get(),
        ];
    }
}