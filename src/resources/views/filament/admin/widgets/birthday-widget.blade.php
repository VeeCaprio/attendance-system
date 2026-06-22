<x-filament::section>
    <x-slot name="heading">Ulang Tahun</x-slot>

    <div class="space-y-3">
        @forelse ($employees as $employee)
            <div class="flex items-center justify-between">
                <div>
                    <div class="font-semibold">{{ $employee->name }}</div>
                    <div class="text-xs text-gray-400">
                        {{ $employee->division?->name ?? '-' }}
                    </div>
                </div>

                <div class="rounded-full bg-primary-600/30 px-3 py-1 text-xs text-primary-300">
                    Hari ini
                </div>
            </div>
        @empty
            <p class="text-sm text-gray-400">Tidak ada ulang tahun hari ini.</p>
        @endforelse
    </div>
</x-filament::section>