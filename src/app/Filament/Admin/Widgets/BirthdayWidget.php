<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Employee;
use Filament\Widgets\Widget;

class BirthdayWidget extends Widget
{
    protected static string $view = 'filament.admin.widgets.birthday-widget';

    protected int|string|array $columnSpan = 'full';

    protected function getViewData(): array
    {
        return [
            'employees' => Employee::query()
                ->with('division')
                ->whereMonth('birth_date', now()->month)
                ->whereDay('birth_date', now()->day)
                ->limit(3)
                ->get(),
        ];
    }
}