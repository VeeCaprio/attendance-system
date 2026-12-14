<x-app-layout>

<div class="min-h-screen bg-gray-950 py-10">

    <div class="mx-auto max-w-6xl px-4">

        <div class="rounded-2xl border border-gray-800 bg-gray-900 p-6 text-white">


            {{-- HEADER --}}
            <div class="mb-6 flex items-center justify-between">

                <div>
                    <h1 class="text-2xl font-bold">
                        Riwayat Absensi
                    </h1>

                    <p class="mt-1 text-sm text-gray-400">
                        Melihat seluruh aktivitas kehadiran kamu.
                    </p>
                </div>


                <a href="{{ route('absen') }}"
                   class="rounded-lg bg-violet-600 px-4 py-2 text-sm font-semibold hover:bg-violet-700">
                    Kembali
                </a>

            </div>



            {{-- FILTER --}}
            <div class="mb-6 rounded-xl border border-gray-800 bg-gray-950 p-5">

                <form method="GET"
                      action="{{ route('attendance.history') }}">


                    <div class="grid grid-cols-1 gap-4 md:grid-cols-3">


                        <div>

                            <label class="mb-2 block text-sm text-gray-400">
                                Dari Tanggal
                            </label>


                            <input
                                type="date"
                                name="start_date"
                                value="{{ request('start_date') }}"
                                class="w-full rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-white"
                            >

                        </div>



                        <div>

                            <label class="mb-2 block text-sm text-gray-400">
                                Sampai Tanggal
                            </label>


                            <input
                                type="date"
                                name="end_date"
                                value="{{ request('end_date') }}"
                                class="w-full rounded-lg border border-gray-700 bg-gray-800 px-3 py-2 text-white"
                            >

                        </div>



                        <div class="flex items-end gap-2">

                            <button
                                type="submit"
                                class="flex-1 rounded-lg bg-violet-600 px-4 py-2 font-semibold hover:bg-violet-700">

                                Cari

                            </button>


                            <a href="{{ route('attendance.history') }}"
                               class="rounded-lg border border-gray-700 px-4 py-2 text-gray-300 hover:bg-gray-800">

                                Reset

                            </a>

                        </div>


                    </div>


                </form>

            </div>




            {{-- TABLE --}}

            <div class="overflow-x-auto">

                <table class="w-full text-sm">


                    <thead>

                        <tr class="border-b border-gray-700 text-gray-400">


                            <th class="px-4 py-3 text-left">
                                Tanggal
                            </th>


                            <th class="px-4 py-3 text-left">
                                Shift
                            </th>


                            <th class="px-4 py-3 text-left">
                                Masuk
                            </th>


                            <th class="px-4 py-3 text-left">
                                Keluar
                            </th>


                            <th class="px-4 py-3 text-left">
                                Durasi
                            </th>


                            <th class="px-4 py-3 text-left">
                                Status
                            </th>


                            <th class="px-4 py-3 text-left">
                                Foto
                            </th>


                        </tr>


                    </thead>



                    <tbody>


                    @forelse($attendances as $attendance)


                        @php

                            $status = $attendance->status ?? 'hadir';


                            $badge = match($status){

                                'leave'
                                => 'bg-violet-500/20 text-violet-300',

                                'izin'
                                => 'bg-blue-500/20 text-blue-300',

                                'sakit'
                                => 'bg-red-500/20 text-red-300',

                                'terlambat'
                                => 'bg-yellow-500/20 text-yellow-300',

                                default
                                => 'bg-green-500/20 text-green-300',

                            };


                            $label = match($status){

                                'leave'
                                => 'Cuti',

                                'izin'
                                => 'Izin',

                                'sakit'
                                => 'Sakit',

                                'terlambat'
                                => 'Terlambat',

                                default
                                => 'Hadir',

                            };


                        @endphp



                        <tr class="border-b border-gray-800 hover:bg-white/5">


                            {{-- TANGGAL --}}
                            <td class="px-4 py-4">

                                {{ $attendance->created_at?->format('d M Y') ?? '-' }}

                            </td>



                            {{-- SHIFT --}}
                            <td class="px-4 py-4">

                                {{ $attendance->shift?->name ?? '-' }}

                            </td>



                            {{-- CHECK IN --}}
                            <td class="px-4 py-4">

                                {{ $attendance->check_in?->format('H:i') ?? '-' }}

                            </td>



                            {{-- CHECK OUT --}}
                            <td class="px-4 py-4">

                                {{ $attendance->check_out?->format('H:i') ?? '-' }}

                            </td>



                            {{-- DURASI --}}
                            <td class="px-4 py-4">

                                @if($attendance->work_duration)

                                    <span class="text-green-300">

                                        {{ floor($attendance->work_duration / 60) }}
                                        jam

                                        {{ $attendance->work_duration % 60 }}
                                        menit

                                    </span>

                                @else

                                    <span class="text-gray-500">
                                        -
                                    </span>

                                @endif

                            </td>



                            {{-- STATUS --}}
                            <td class="px-4 py-4">


                                <span class="rounded-full px-3 py-1 text-xs font-semibold {{ $badge }}">

                                    {{ $label }}

                                </span>


                            </td>



                            {{-- FOTO --}}
                            <td class="px-4 py-4">


                                @if($attendance->photo)


                                    <a
                                        href="{{ asset('storage/'.$attendance->photo) }}"
                                        target="_blank"
                                        class="rounded-lg bg-white/10 px-3 py-1 text-xs hover:bg-white/20">

                                        Lihat Foto

                                    </a>


                                @else


                                    <span class="text-gray-500">
                                        -
                                    </span>


                                @endif

                                @if($attendance->check_out_photo)

                                    <a
                                        href="{{ asset('storage/'.$attendance->check_out_photo) }}"
                                        target="_blank"
                                        class="mt-1 inline-block rounded-lg bg-white/10 px-3 py-1 text-xs hover:bg-white/20">

                                        Foto Check-Out

                                    </a>

                                @endif


                            </td>


                        </tr>



                    @empty


                        <tr>

                            <td colspan="7"
                                class="py-10 text-center text-gray-400">

                                Belum ada data absensi.

                            </td>

                        </tr>


                    @endforelse



                    </tbody>


                </table>


            </div>


        </div>

    </div>


</div>


</x-app-layout>