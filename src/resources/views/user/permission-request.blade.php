<x-app-layout>
    <div class="lg-page max-w-2xl">
        <div class="mb-6">
            <p class="lg-eyebrow">Permit &amp; sick leave</p>
            <h1 class="lg-page-title">Pengajuan Izin &amp; Sakit</h1>
            <p class="lg-page-subtitle">Sampaikan izin atau sakit dengan detail yang lengkap.</p>
        </div>

        @if ($errors->any())
            <div class="lg-flash lg-flash-danger mb-5">
                <ul class="list-inside list-disc space-y-1">
                    @foreach ($errors->all() as $error)
                        <li>{{ $error }}</li>
                    @endforeach
                </ul>
            </div>
        @endif

        @if (session('success'))
            <div class="lg-flash lg-flash-success mb-5">{{ session('success') }}</div>
        @endif

        <div class="lg-card p-6 sm:p-8">
            <form method="POST" action="{{ route('user.permission.store') }}" class="space-y-5">
                @csrf

                <div class="grid gap-5 sm:grid-cols-2">
                    <div>
                        <label for="type" class="lg-label">Jenis pengajuan</label>
                        <select id="type" name="type" class="lg-select" required>
                            <option value="izin" @selected(old('type') === 'izin')>Izin</option>
                            <option value="sakit" @selected(old('type') === 'sakit')>Sakit</option>
                        </select>
                    </div>

                    <div>
                        <label for="date" class="lg-label">Tanggal</label>
                        <input id="date" type="date" name="date" value="{{ old('date') }}" class="lg-input" required>
                    </div>
                </div>

                <div>
                    <label for="reason" class="lg-label">Keterangan</label>
                    <textarea id="reason" name="reason" class="lg-textarea" placeholder="Tuliskan keterangan izin atau sakit..." required>{{ old('reason') }}</textarea>
                </div>

                <div class="flex flex-wrap items-center gap-3 pt-1">
                    <button type="submit" class="lg-btn lg-btn-primary">
                        <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 19l9 2-9-18-9 18 9-2zm0 0v-8"/>
                        </svg>
                        Kirim pengajuan
                    </button>

                    <a href="{{ route('user.permission.history') }}" class="lg-btn">Riwayat izin</a>
                </div>
            </form>
        </div>
    </div>
</x-app-layout>
