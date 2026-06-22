<x-filament::section>
    <x-slot name="heading">Ringkasan Shift Hari Ini</x-slot>

    <div class="space-y-4">
        @forelse ($shifts as $shift)
            <div>
                <div class="flex justify-between">
                    <span class="font-semibold">{{ $shift->name }}</span>
                    <span>{{ $shift->employees_count }} pegawai</span>
                </div>

                <div class="text-xs text-gray-400">
                    {{ $shift->start_time }} - {{ $shift->end_time }}
                </div>
            </div>
        @empty
            <p class="text-sm text-gray-400">
                Belum ada shift.
            </p>
        @endforelse
    </div>
</x-filament::section>