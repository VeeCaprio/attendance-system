<x-filament-panels::page>
    <form wire:submit="save" class="space-y-6">
        {{ $this->form }}

        <div class="flex flex-wrap items-center gap-3">
            <x-filament::button type="submit" icon="heroicon-o-check">
                Simpan Pengaturan
            </x-filament::button>

            @if ($this->mapUrl)
                <a
                    href="{{ $this->mapUrl }}"
                    target="_blank"
                    rel="noopener noreferrer"
                    class="text-sm font-medium text-primary-600 underline underline-offset-4 hover:text-primary-500 dark:text-primary-400"
                >
                    Buka lokasi di Google Maps
                </a>
            @endif
        </div>
    </form>

    <x-filament-actions::modals />
</x-filament-panels::page>
