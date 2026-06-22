<x-app-layout>
    <div class="min-h-screen bg-gray-950 py-10">
        <div class="mx-auto max-w-2xl px-4">

            <div class="mb-6">
                <h1 class="text-2xl font-bold text-white">
                    Pengajuan Cuti
                </h1>

                <p class="mt-1 text-sm text-gray-400">
                    Ajukan cuti dan tunggu persetujuan dari admin.
                </p>
            </div>

            <div class="rounded-2xl border border-gray-800 bg-gray-900 p-6 text-white">

                @if (session('success'))
                    <div class="mb-4 rounded-lg border border-green-500/20 bg-green-500/10 p-3 text-green-300">
                        {{ session('success') }}
                    </div>
                @endif

                @if (session('error'))
                    <div class="mb-4 rounded-lg border border-red-500/20 bg-red-500/10 p-3 text-red-300">
                        {{ session('error') }}
                    </div>
                @endif

                <form method="POST" action="{{ route('user.leave.store') }}" class="space-y-5">
                    @csrf

                    {{-- TANGGAL MULAI --}}
                    <div>
                        <label class="mb-2 block text-sm font-medium text-gray-300">
                            Tanggal Mulai
                        </label>

                        <input
                            type="date"
                            name="start_date"
                            value="{{ old('start_date') }}"
                            class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-3 text-white focus:border-violet-500 focus:outline-none"
                            required
                        >

                        @error('start_date')
                            <p class="mt-1 text-sm text-red-400">
                                {{ $message }}
                            </p>
                        @enderror
                    </div>

                    {{-- TANGGAL SELESAI --}}
                    <div>
                        <label class="mb-2 block text-sm font-medium text-gray-300">
                            Tanggal Selesai
                        </label>

                        <input
                            type="date"
                            name="end_date"
                            value="{{ old('end_date') }}"
                            class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-3 text-white focus:border-violet-500 focus:outline-none"
                            required
                        >

                        @error('end_date')
                            <p class="mt-1 text-sm text-red-400">
                                {{ $message }}
                            </p>
                        @enderror
                    </div>

                    {{-- ALASAN --}}
                    <div>
                        <label class="mb-2 block text-sm font-medium text-gray-300">
                            Alasan Cuti
                        </label>

                        <textarea
                            name="reason"
                            rows="5"
                            class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-3 text-white focus:border-violet-500 focus:outline-none"
                            required
                        >{{ old('reason') }}</textarea>

                        @error('reason')
                            <p class="mt-1 text-sm text-red-400">
                                {{ $message }}
                            </p>
                        @enderror
                    </div>

                    {{-- BUTTON --}}
                    <div class="flex items-center justify-between pt-2">

                        <a
                            href="{{ url('/absen') }}"
                            class="rounded-lg border border-gray-700 px-4 py-2 text-sm text-gray-300 hover:bg-gray-800"
                        >
                            Kembali
                        </a>

                        <button
                            type="submit"
                            class="rounded-lg bg-violet-600 px-5 py-2.5 font-semibold text-white hover:bg-violet-700"
                        >
                            Kirim Pengajuan
                        </button>

                    </div>

                </form>

            </div>
        </div>
    </div>
</x-app-layout>