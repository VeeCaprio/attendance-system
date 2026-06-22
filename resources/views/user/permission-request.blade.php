<x-app-layout>
    <div class="min-h-screen bg-gray-950 py-10">
        <div class="mx-auto max-w-2xl px-4">

            <div class="mb-6">
                <h1 class="text-2xl font-bold text-white">
                    Pengajuan Izin & Sakit
                </h1>

                <p class="mt-1 text-sm text-gray-400">
                    Ajukan izin atau sakit dan tunggu persetujuan dari admin.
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

                <form method="POST" action="{{ route('user.permission.store') }}" class="space-y-5">
                    @csrf

                    {{-- TIPE --}}
                    <div>
                        <label class="mb-2 block text-sm font-medium text-gray-300">
                            Tipe Pengajuan
                        </label>

                        <select
                            name="type"
                            class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-3 text-white focus:border-violet-500 focus:outline-none"
                            required
                        >
                            <option value="">Pilih Tipe</option>
                            <option value="izin" @selected(old('type') == 'izin')>
                                Izin
                            </option>
                            <option value="sakit" @selected(old('type') == 'sakit')>
                                Sakit
                            </option>
                        </select>

                        @error('type')
                            <p class="mt-1 text-sm text-red-400">
                                {{ $message }}
                            </p>
                        @enderror
                    </div>

                    {{-- TANGGAL --}}
                    <div>
                        <label class="mb-2 block text-sm font-medium text-gray-300">
                            Tanggal
                        </label>

                        <input
                            type="date"
                            name="date"
                            value="{{ old('date') }}"
                            class="w-full rounded-lg border border-gray-700 bg-gray-800 px-4 py-3 text-white focus:border-violet-500 focus:outline-none"
                            required
                        >

                        @error('date')
                            <p class="mt-1 text-sm text-red-400">
                                {{ $message }}
                            </p>
                        @enderror
                    </div>

                    {{-- ALASAN --}}
                    <div>
                        <label class="mb-2 block text-sm font-medium text-gray-300">
                            Alasan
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
                            href="{{ route('absen') }}"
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