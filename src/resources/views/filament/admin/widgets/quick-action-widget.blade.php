<x-filament::section>
    <x-slot name="heading">Aksi Cepat</x-slot>

    <div class="grid grid-cols-4 gap-3">
        @foreach ($actions as $action)
            <a href="{{ $action['url'] }}" class="text-center">
                <div class="mx-auto mb-2 flex h-11 w-11 items-center justify-center rounded-full bg-primary-600/25 text-primary-200 ring-1 ring-white/10">
                    <x-filament::icon :icon="$action['icon']" class="h-5 w-5" />
                </div>

                <div class="text-xs text-gray-400">
                    {{ $action['label'] }}
                </div>
            </a>
        @endforeach
    </div>
</x-filament::section>