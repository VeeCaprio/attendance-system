<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Attendance;
use App\Models\Employee;
use App\Models\LeaveRequest;
use App\Models\PermissionRequest;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

class AdminStatsOverview extends StatsOverviewWidget
{
    protected function getStats(): array
    {
        return [
            Stat::make('Total Pegawai', Employee::count())
                ->description('Pegawai terdaftar')
                ->icon('heroicon-o-users'),

            Stat::make('Hadir Hari Ini', Attendance::whereDate('created_at', today())->count())
                ->description('Absensi hari ini')
                ->icon('heroicon-o-calendar-days'),

            Stat::make('Cuti Pending', LeaveRequest::where('status', 'pending')->count())
                ->description('Menunggu approval')
                ->color('warning')
                ->icon('heroicon-o-briefcase'),

            Stat::make('Izin/Sakit Pending', PermissionRequest::where('status', 'pending')->count())
                ->description('Menunggu approval')
                ->color('warning')
                ->icon('heroicon-o-heart'),
        ];
    }
}