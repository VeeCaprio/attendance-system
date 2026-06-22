<x-filament::section>
    <x-slot name="heading">Pegawai Terlambat Terbanyak</x-slot>

    <div class="space-y-3">
        @forelse ($employees as $index => $employee)
            <div class="flex items-center justify-between">
                <div>
                    <div class="font-semibold">
                        {{ $index + 1 }}. {{ $employee->name }}
                    </div>
                    <div class="text-xs text-gray-400">
                        {{ $employee->division?->name ?? '-' }}
                    </div>
                </div>

                <div class="text-right font-bold text-warning-500">
                    {{ $employee->late_count }}x
                </div>
            </div>
        @empty
            <p class="text-sm text-gray-400">Belum ada data keterlambatan.</p>
        @endforelse
    </div>
</x-filament::section>