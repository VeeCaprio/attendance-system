<?php

namespace App\Filament\Admin\Pages;

use Filament\Pages\Page;
use App\Filament\Admin\Widgets\AdminStatsOverview;

class Dashboard extends Page

{
    public function getWidgets(): array
{
    return [
        AdminStatsOverview::class,
        AttendanceChart::class,
    ];
}
    protected static ?string $navigationIcon = 'heroicon-o-home';

    protected static string $view = 'filament.admin.pages.dashboard';

    protected static ?string $title = 'Dashboard';
}

