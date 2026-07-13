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

            Stat::make(
                'Total Pegawai',
                Employee::count()
            )
                ->description('Pegawai terdaftar')
                ->descriptionIcon('heroicon-m-users')
                ->icon('heroicon-o-users'),


            Stat::make(
                'Hadir Hari Ini',
                Attendance::whereDate('created_at', today())
                    ->whereIn('status', [
                        'hadir',
                        'terlambat',
                    ])
                    ->count()
            )
                ->description('Pegawai melakukan absensi')
                ->descriptionIcon('heroicon-m-calendar-days')
                ->icon('heroicon-o-calendar-days')
                ->color('success'),


            Stat::make(
                'Cuti Pending',
                LeaveRequest::where('status', 'pending')
                    ->count()
            )
                ->description('Menunggu approval admin')
                ->descriptionIcon('heroicon-m-clock')
                ->icon('heroicon-o-briefcase')
                ->color('warning'),


            Stat::make(
                'Izin/Sakit Pending',
                PermissionRequest::where('status', 'pending')
                    ->count()
            )
                ->description('Menunggu approval admin')
                ->descriptionIcon('heroicon-m-clock')
                ->icon('heroicon-o-heart')
                ->color('danger'),

        ];
    }
}