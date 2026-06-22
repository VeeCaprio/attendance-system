<x-app-layout>
    <div class="min-h-screen bg-gray-950 py-10">
        <div class="mx-auto max-w-2xl px-4">
            <div class="rounded-2xl border border-gray-800 bg-gray-900 p-6 text-white">
                <h1 class="mb-6 text-xl font-bold">Pengajuan Izin & Sakit</h1>

                <form method="POST" action="{{ route('user.permission.store') }}" class="space-y-4">
                    @csrf

                    <select name="type" class="w-full rounded bg-gray-800" required>
                        <option value="izin">Izin</option>
                        <option value="sakit">Sakit</option>
                    </select>

                    <input type="date" name="date" class="w-full rounded bg-gray-800" required>

                    <textarea name="reason" class="w-full rounded bg-gray-800" placeholder="Alasan" required></textarea>

                    <button class="rounded bg-violet-600 px-4 py-2">
                        Kirim
                    </button>
                </form>
            </div>
        </div>
    </div>
</x-app-layout>
