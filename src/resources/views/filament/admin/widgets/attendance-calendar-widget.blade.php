<x-filament::section>
    <x-slot name="heading">
        Kalender Kehadiran
    </x-slot>

    <div class="space-y-2">
        @foreach($attendances as $attendance)
            <div class="flex justify-between text-sm">
                <span>
                    {{ $attendance->created_at?->format('d M Y') }}
                </span>

                <span>
                    @if($attendance->is_late)
                        🔴 Terlambat
                    @else
                        🟢 Hadir
                    @endif
                </span>
            </div>
        @endforeach
    </div>
</x-filament::section>