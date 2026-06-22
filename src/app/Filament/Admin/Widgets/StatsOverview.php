<?php

namespace App\Filament\Admin\Widgets;

use App\Models\Attendance;
use App\Models\Employee;
use Filament\Widgets\StatsOverviewWidget as BaseWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;

class StatsOverview extends BaseWidget
{
    protected static ?int $sort = 1;

    protected int|string|array $columnSpan = 12;

    protected function getStats(): array
    {
        $totalEmployees = Employee::where('is_active', true)->count();

        $todayAttendance = Attendance::query()
            ->whereDate('created_at', today())
            ->count();

        $lateToday = Attendance::query()
            ->whereDate('created_at', today())
            ->where('is_late', true)
            ->count();

        $notPresent = max(0, $totalEmployees - $todayAttendance);

        $attendanceRate = $totalEmployees > 0
            ? round(($todayAttendance / $totalEmployees) * 100, 2)
            : 0;

        $lateRate = $totalEmployees > 0
            ? round(($lateToday / $totalEmployees) * 100, 2)
            : 0;

        $absentRate = $totalEmployees > 0
            ? round(($notPresent / $totalEmployees) * 100, 2)
            : 0;

        return [
            Stat::make('Total Pegawai', $totalEmployees)
                ->description('Semua pegawai terdaftar')
                ->descriptionIcon('heroicon-m-arrow-trending-up')
                ->icon('heroicon-o-users')
                ->color('primary')
                ->chart([10, 12, 15, 18, 20, 22, 25])
                ->extraAttributes([
                    'class' => 'rounded-2xl border border-white/10 bg-white/5 shadow-lg',
                ]),

            Stat::make('Hadir Hari Ini', $todayAttendance)
                ->description("{$attendanceRate}% dari total pegawai")
                ->descriptionIcon('heroicon-m-check-circle')
                ->icon('heroicon-o-shield-check')
                ->color('success')
                ->chart([65, 70, 80, 75, 90, 88, 94])
                ->extraAttributes([
                    'class' => 'rounded-2xl border border-white/10 bg-white/5 shadow-lg',
                ]),

            Stat::make('Terlambat', $lateToday)
                ->description("{$lateRate}% dari total pegawai")
                ->descriptionIcon('heroicon-m-clock')
                ->icon('heroicon-o-clock')
                ->color('warning')
                ->chart([3, 4, 5, 3, 2, 4, 1])
                ->extraAttributes([
                    'class' => 'rounded-2xl border border-white/10 bg-white/5 shadow-lg',
                ]),

            Stat::make('Belum Absen', $notPresent)
                ->description("{$absentRate}% dari total pegawai")
                ->descriptionIcon('heroicon-m-arrow-trending-down')
                ->icon('heroicon-o-x-circle')
                ->color('danger')
                ->chart([8, 7, 6, 5, 4, 3, 2])
                ->extraAttributes([
                    'class' => 'rounded-2xl border border-white/10 bg-white/5 shadow-lg',
                ]),
        ];
    }
}