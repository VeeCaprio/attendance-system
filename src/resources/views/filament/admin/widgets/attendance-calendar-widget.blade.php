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

                <span class="inline-flex items-center gap-1.5">
                    @if($attendance->is_late)
                        <span class="h-2 w-2 rounded-full bg-danger-400"></span>
                        Terlambat
                    @else
                        <span class="h-2 w-2 rounded-full bg-success-400"></span>
                        Hadir
                    @endif
                </span>
            </div>
        @endforeach
    </div>
</x-filament::section>