<x-filament-panels::page>
    <div class="space-y-6">
        {{-- Header ala "Welcome, Nadia" --}}
        <div class="flex flex-col gap-4 xl:flex-row xl:items-center xl:justify-between">
            <div>
                <h1 class="helios-welcome text-3xl font-extrabold">
                    Selamat datang, Admin
                </h1>
                <p class="mt-1 text-sm text-pink-100/60">
                    Berikut ringkasan absensi kantor hari ini.
                </p>
            </div>

            <div class="helios-date-pill">
                <x-filament::icon icon="heroicon-o-calendar-days" class="h-4 w-4 text-rose-300" />
                {{ now()->translatedFormat('l, d F Y') }}
            </div>
        </div>

        {{-- Pill tabs navigasi cepat --}}
        <div class="helios-tabs">
            <a href="/admin" class="helios-tab is-active">
                <x-filament::icon icon="heroicon-o-home" class="h-4 w-4" />
                Dashboard
            </a>
            <a href="/admin/attendances" class="helios-tab">
                <x-filament::icon icon="heroicon-o-calendar-days" class="h-4 w-4" />
                Absensi
            </a>
            <a href="/admin/leave-requests" class="helios-tab">
                <x-filament::icon icon="heroicon-o-briefcase" class="h-4 w-4" />
                Pengajuan
            </a>
            <a href="/admin/attendance-report" class="helios-tab">
                <x-filament::icon icon="heroicon-o-document-chart-bar" class="h-4 w-4" />
                Laporan
            </a>
        </div>

        <div class="grid grid-cols-1 gap-6 xl:grid-cols-3">
            <div class="space-y-6 xl:col-span-2">
                @livewire(\App\Filament\Admin\Widgets\StatsOverview::class)

                @livewire(\App\Filament\Admin\Widgets\AttendanceChart::class)

                <div class="grid grid-cols-1 gap-6 xl:grid-cols-2">
                    @livewire(\App\Filament\Admin\Widgets\TopEmployeeWidget::class)
                    @livewire(\App\Filament\Admin\Widgets\LateEmployeeWidget::class)
                </div>

                @livewire(\App\Filament\Admin\Widgets\LatestAccessLogs::class)
            </div>

            <div class="space-y-6">
                {{-- CTA ala "Decisions Powered by Data" --}}
                <div class="helios-cta">
                    <div class="helios-cta-title">Wawasan &amp; Rekap Absensi</div>
                    <p class="helios-cta-desc">
                        Pantau kehadiran, ketepatan waktu, dan rekap periodik
                        dalam satu laporan lengkap.
                    </p>
                    <a href="/admin/attendance-report" class="helios-cta-btn">
                        <x-filament::icon icon="heroicon-o-arrow-top-right-on-square" class="h-4 w-4" />
                        Buka Rekap Absensi
                    </a>
                </div>

                @livewire(\App\Filament\Admin\Widgets\ShiftSummaryWidget::class)
                @livewire(\App\Filament\Admin\Widgets\AttendanceCalendarWidget::class)
                @livewire(\App\Filament\Admin\Widgets\AnnouncementWidget::class)
                @livewire(\App\Filament\Admin\Widgets\BirthdayWidget::class)
                @livewire(\App\Filament\Admin\Widgets\QuickActionWidget::class)
            </div>
        </div>
    </div>
</x-filament-panels::page>
