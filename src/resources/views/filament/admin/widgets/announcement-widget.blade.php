<x-filament::section>
    <x-slot name="heading">
        Pengumuman
    </x-slot>

    <div class="space-y-3">
        @forelse ($announcements as $announcement)
            <div>
                <div class="font-semibold">
                    {{ $announcement->title }}
                </div>

                <div class="text-sm text-gray-400">
                    {{ $announcement->content }}
                </div>

                <div class="mt-1 text-xs text-gray-500">
                    {{ $announcement->created_at->diffForHumans() }}
                </div>
            </div>
        @empty
            <p class="text-sm text-gray-400">
                Belum ada pengumuman.
            </p>
        @endforelse
    </div>
</x-filament::section>