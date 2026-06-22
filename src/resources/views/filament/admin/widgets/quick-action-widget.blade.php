<x-filament::section>
    <x-slot name="heading">Aksi Cepat</x-slot>

    <div class="grid grid-cols-4 gap-3">
        @foreach ($actions as $action)
            <a href="{{ $action['url'] }}" class="text-center">
                <div class="mx-auto mb-2 flex h-11 w-11 items-center justify-center rounded-full bg-primary-600/30 text-lg">
                    {{ $action['icon'] }}
                </div>

                <div class="text-xs text-gray-400">
                    {{ $action['label'] }}
                </div>
            </a>
        @endforeach
    </div>
</x-filament::section>