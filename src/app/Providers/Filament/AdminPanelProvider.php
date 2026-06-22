<?php

namespace App\Providers\Filament;

use Filament\Http\Middleware\Authenticate;
use Filament\Http\Middleware\DisableBladeIconComponents;
use Filament\Http\Middleware\DispatchServingFilamentEvent;
use Filament\Navigation\NavigationGroup;
use Filament\Pages;
use Filament\Panel;
use Filament\PanelProvider;
use Filament\Support\Colors\Color;
use Filament\Widgets;
use Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse;
use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Http\Middleware\VerifyCsrfToken;
use Illuminate\Routing\Middleware\SubstituteBindings;
use Illuminate\Session\Middleware\AuthenticateSession;
use Illuminate\Session\Middleware\StartSession;
use Illuminate\View\Middleware\ShareErrorsFromSession;
use Filament\Navigation\NavigationItem;

class AdminPanelProvider extends PanelProvider
{
    public function panel(Panel $panel): Panel
    {
        return $panel
            ->default()
            ->id('admin')
            ->path('admin')
            ->login()
            ->brandName('AttendanceSys')
            ->brandLogo(null)
            ->darkMode(true)
            ->colors([
                'primary'   => Color::Violet,
                'gray'      => Color::Slate,
                'info'      => Color::Blue,
                'success'   => Color::Emerald,
                'warning'   => Color::Amber,
                'danger'    => Color::Rose,
            ])
            ->font('Inter')
            ->viteTheme('resources/css/filament/admin/theme.css')
            ->navigationGroups([
                NavigationGroup::make('ABSENSI'),
                NavigationGroup::make('MANAJEMEN'),
                NavigationGroup::make('LAPORAN'),
                NavigationGroup::make('PENGATURAN'),
            ])
            ->navigationItems([
        NavigationItem::make('Attendances')
            ->icon('heroicon-o-calendar-days')
            ->group('ABSENSI')
            ->sort(1)
            ->url('/admin/attendances'),

        NavigationItem::make('Employees')
            ->icon('heroicon-o-users')
            ->group('MANAJEMEN')
            ->sort(1)
            ->url('/admin/employees'),

        NavigationItem::make('Divisions')
            ->icon('heroicon-o-building-office')
            ->group('MANAJEMEN')
            ->sort(2)
            ->url('/admin/divisions'),

        NavigationItem::make('Shifts')
            ->icon('heroicon-o-clock')
            ->group('ABSENSI')
            ->sort(4)
            ->url('/admin/shifts'),
            NavigationItem::make('Riwayat Absensi')
                ->icon('heroicon-o-clipboard-document-list')
                ->group('ABSENSI')
                ->url('/admin/attendances'),

            NavigationItem::make('Rekap Absensi')
                ->icon('heroicon-o-document-chart-bar')
                ->group('ABSENSI')
                ->url('/admin/attendances'),

            NavigationItem::make('Pengajuan Cuti')
                ->icon('heroicon-o-briefcase')
                ->group('MANAJEMEN')
                ->url('/admin/leave-requests'),

            NavigationItem::make('Izin & Sakit')
                ->icon('heroicon-o-heart')
                ->group('MANAJEMEN')
                ->url('/admin/permission-requests'),

            NavigationItem::make('Laporan Cuti')
                ->icon('heroicon-o-document')
                ->group('LAPORAN')
                ->url('/admin/leave-requests'),

            NavigationItem::make('Pengaturan')
                ->icon('heroicon-o-cog-6-tooth')
                ->group('PENGATURAN')
                ->url('/admin'),

            NavigationItem::make('Audit Log')
                ->icon('heroicon-o-shield-check')
                ->group('PENGATURAN')
                ->url('/admin'),
            ])
            ->sidebarCollapsibleOnDesktop()
            ->discoverResources(in: app_path('Filament/Admin/Resources'), for: 'App\\Filament\\Admin\\Resources')
            ->discoverPages(in: app_path('Filament/Admin/Pages'), for: 'App\\Filament\\Admin\\Pages')
            ->pages([
                \App\Filament\Admin\Pages\Dashboard::class,
            ])
            
            ->discoverWidgets(
                in: app_path('Filament/Admin/Widgets'),
                for: 'App\\Filament\\Admin\\Widgets'
            )
            ->widgets([
                
            ])
            ->middleware([
                EncryptCookies::class,
                AddQueuedCookiesToResponse::class,
                StartSession::class,
                AuthenticateSession::class,
                ShareErrorsFromSession::class,
                VerifyCsrfToken::class,
                SubstituteBindings::class,
                DisableBladeIconComponents::class,
                DispatchServingFilamentEvent::class,
            ])
            ->authMiddleware([
                Authenticate::class,
            ]);
    }
}