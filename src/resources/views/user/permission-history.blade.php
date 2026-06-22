<x-app-layout>
    <div class="min-h-screen bg-gray-950 py-10">
        <div class="mx-auto max-w-5xl px-4">
            <h1 class="mb-6 text-2xl font-bold text-white">Riwayat Izin & Sakit</h1>

            <div class="rounded-2xl border border-gray-800 bg-gray-900 p-6">
                @forelse ($permissionRequests as $request)
                    <div class="flex justify-between border-b border-gray-800 py-4">
                        <div>
                            <p class="font-semibold text-white">
                                {{ ucfirst($request->type) }} - {{ $request->date?->format('d M Y') }}
                            </p>
                            <p class="text-sm text-gray-400">{{ $request->reason }}</p>
                        </div>

                        <span class="rounded-full px-3 py-1 text-xs
                            {{ $request->status === 'approved' ? 'bg-green-500/20 text-green-300' : '' }}
                            {{ $request->status === 'pending' ? 'bg-yellow-500/20 text-yellow-300' : '' }}
                            {{ $request->status === 'rejected' ? 'bg-red-500/20 text-red-300' : '' }}">
                            {{ ucfirst($request->status) }}
                        </span>
                    </div>
                @empty
                    <p class="text-gray-400">Belum ada pengajuan izin/sakit.</p>
                @endforelse
            </div>
        </div>
    </div>
</x-app-layout>