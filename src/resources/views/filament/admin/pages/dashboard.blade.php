<x-filament-panels::page>
    <div class="space-y-6">
        <div class="flex flex-col gap-4 xl:flex-row xl:items-center xl:justify-between">
            <div>
                <h1 class="text-2xl font-bold text-white">
                    Selamat datang kembali, Admin
                </h1>
                <p class="text-sm text-gray-400">
                    Berikut ringkasan absensi hari ini.
                </p>
            </div>

            <div class="flex items-center gap-2 rounded-2xl border border-white/10 bg-white/5 px-5 py-3.5 text-sm font-semibold text-white backdrop-blur">
                <x-filament::icon icon="heroicon-o-calendar-days" class="h-4 w-4 text-primary-300" />
                {{ now()->translatedFormat('l, d F Y') }}
            </div>
        </div>

        @livewire(\App\Filament\Admin\Widgets\StatsOverview::class)

        <div class="grid grid-cols-1 gap-6 xl:grid-cols-3">
            <div class="space-y-6 xl:col-span-2">
                @livewire(\App\Filament\Admin\Widgets\AttendanceChart::class)

                <div class="grid grid-cols-1 gap-6 xl:grid-cols-2">
                    @livewire(\App\Filament\Admin\Widgets\TopEmployeeWidget::class)
                    @livewire(\App\Filament\Admin\Widgets\LateEmployeeWidget::class)
                </div>

                @livewire(\App\Filament\Admin\Widgets\LatestAccessLogs::class)
            </div>

          <div class="space-y-6">
                   @livewire(\App\Filament\Admin\Widgets\ShiftSummaryWidget::class)
                @livewire(\App\Filament\Admin\Widgets\AttendanceCalendarWidget::class)
              @livewire(\App\Filament\Admin\Widgets\AnnouncementWidget::class)
           @livewire(\App\Filament\Admin\Widgets\BirthdayWidget::class)
          @livewire(\App\Filament\Admin\Widgets\QuickActionWidget::class)
      </div>
        </div>
    </div>
</x-filament-panels::page>