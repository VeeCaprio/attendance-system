<!DOCTYPE html>
<html lang="id" class="dark">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employees · AttendanceSys</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com"></script>
    <link rel="stylesheet" href="{{ asset('css/liquid-glass.css') }}?v={{ filemtime(public_path('css/liquid-glass.css')) }}">
    <style>
        .modal-overlay { background: rgba(2, 6, 23, 0.72); backdrop-filter: blur(10px); }
        .lg-app select option { background: #0b1224; color: #f8fafc; }
        .row-hover:hover { background: rgba(255, 255, 255, 0.045); }
    </style>
</head>

<body class="lg-body lg-app min-h-screen text-white">
<div class="lg-aurora" aria-hidden="true">
    <span></span>
    <span></span>
    <span></span>
</div>

<div class="lg-shell">

    {{-- SIDEBAR --}}
    <aside class="lg-sidebar">
        <div class="lg-sidebar-brand">
            <a href="{{ route('absen') }}" class="lg-brand-icon" aria-label="AttendanceSys">
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                </svg>
            </a>
            <div>
                <p class="lg-brand-title">AttendanceSys</p>
                <p class="lg-brand-subtitle">Employee Portal</p>
            </div>
        </div>

        <div class="lg-profile-card">
            <div class="lg-avatar">{{ strtoupper(substr(auth()->user()->name, 0, 1)) }}</div>
            <div class="min-w-0">
                <p class="truncate text-sm font-semibold text-white">{{ auth()->user()->name }}</p>
                <p class="text-[0.68rem] uppercase tracking-[0.14em] text-slate-400">Employee</p>
            </div>
        </div>

        <nav class="lg-nav flex-1">
            <a href="{{ route('absen') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6"/>
                </svg>
                Dashboard
            </a>

            <a href="{{ route('attendance.history') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z"/>
                </svg>
                Riwayat Absensi
            </a>

            <a href="{{ route('user.leave.create') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 7V3m8 4V3m-9 8h10M5 21h14a2 2 0 002-2V7a2 2 0 00-2-2H5a2 2 0 00-2 2v12a2 2 0 002 2z"/>
                </svg>
                Pengajuan Cuti
            </a>

            <a href="{{ route('user.permission.create') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4.318 6.318a4.5 4.5 0 000 6.364L12 20.364l7.682-7.682a4.5 4.5 0 00-6.364-6.364L12 7.636l-1.318-1.318a4.5 4.5 0 00-6.364 0z"/>
                </svg>
                Izin &amp; Sakit
            </a>

            <a href="{{ route('profile.edit') }}" class="lg-nav-link">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                </svg>
                Profil
            </a>

            @if(auth()->user()->hasRole('super_admin'))
                <a href="{{ route('employees.index') }}" class="lg-nav-link active">
                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"/>
                    </svg>
                    Employees
                </a>
            @endif
        </nav>

        <form action="{{ route('logout') }}" method="POST" class="mt-4">
            @csrf
            <button type="submit" class="lg-nav-link lg-nav-link-danger w-full">
                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"/>
                </svg>
                Logout
            </button>
        </form>
    </aside>

    {{-- MAIN --}}
    <main class="lg-main lg-content">
        <div class="lg-page">
            {{-- HEADER --}}
            <div class="mb-8 flex flex-col gap-4 sm:flex-row sm:items-start sm:justify-between">
                <div>
                    <p class="lg-eyebrow">People directory</p>
                    <h1 class="lg-page-title">Employees</h1>
                    <p class="lg-page-subtitle">Kelola anggota tim, divisi, dan shift kerja.</p>
                </div>
                <button onclick="document.getElementById('modalAdd').classList.remove('hidden')"
                    class="lg-btn lg-btn-primary w-fit">
                    <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/>
                    </svg>
                    Add Employee
                </button>
            </div>

            {{-- FLASH --}}
            @if(session('success'))
            <div class="lg-flash lg-flash-success mb-6 flex items-center gap-3 text-sm">
                <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
                {{ session('success') }}
            </div>
            @endif

            {{-- STATS --}}
            <div class="mb-8 grid grid-cols-1 gap-4 sm:grid-cols-3">
                <div class="lg-card lg-card-hover p-5">
                    <p class="text-xs uppercase tracking-wider text-slate-400">Total Employees</p>
                    <h2 class="lg-stat-value">{{ $employees->count() }}</h2>
                </div>
                <div class="lg-card lg-card-hover p-5">
                    <p class="text-xs uppercase tracking-wider text-slate-400">Active</p>
                    <h2 class="lg-stat-value !bg-none text-emerald-300">{{ $employees->where('is_active', true)->count() }}</h2>
                </div>
                <div class="lg-card lg-card-hover p-5">
                    <p class="text-xs uppercase tracking-wider text-slate-400">Inactive</p>
                    <h2 class="lg-stat-value !bg-none text-rose-300">{{ $employees->where('is_active', false)->count() }}</h2>
                </div>
            </div>

            {{-- SEARCH --}}
            <div class="lg-card mb-4 flex items-center gap-3 p-4">
                <svg class="h-4 w-4 flex-shrink-0 text-slate-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
                </svg>
                <input type="search" id="searchInput" placeholder="Search employees..." class="w-full flex-1 border-0 bg-transparent p-1 text-sm text-white placeholder:text-slate-500 focus:ring-0" onkeyup="filterTable()">
            </div>

            {{-- TABLE --}}
            <div class="lg-card overflow-hidden">
                <div class="overflow-x-auto">
                    <table class="lg-table" id="employeeTable">
                        <thead>
                            <tr>
                                <th>Employee</th>
                                <th>Division</th>
                                <th>Shift</th>
                                <th>Status</th>
                                <th>Join Date</th>
                                <th class="text-right">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            @forelse($employees as $employee)
                            <tr class="row-hover">
                                <td>
                                    <div class="flex items-center gap-3">
                                        <div class="lg-avatar !h-9 !w-9 !flex-none !text-xs">
                                            {{ strtoupper(substr($employee->name, 0, 1)) }}
                                        </div>
                                        <div>
                                            <p class="text-sm font-medium text-white">{{ $employee->name }}</p>
                                            <p class="text-xs text-slate-400">{{ $employee->email }}</p>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <span class="text-sm text-slate-300">{{ $employee->division->name ?? '-' }}</span>
                                </td>
                                <td>
                                    <span class="lg-badge lg-badge-violet">{{ $employee->shift->name ?? '-' }}</span>
                                </td>
                                <td>
                                    @if($employee->is_active)
                                        <span class="lg-badge lg-badge-success">● Active</span>
                                    @else
                                        <span class="lg-badge lg-badge-danger">● Inactive</span>
                                    @endif
                                </td>
                                <td class="whitespace-nowrap text-sm text-slate-400">
                                    {{ $employee->join_date ? $employee->join_date->format('d M Y') : '-' }}
                                </td>
                                <td>
                                    <div class="flex items-center justify-end gap-2">
                                        <button class="rounded-lg p-2 text-sky-300 transition hover:bg-white/10" title="View">
                                            <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/>
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>
                                            </svg>
                                        </button>
                                        <button class="rounded-lg p-2 text-amber-300 transition hover:bg-white/10" title="Edit">
                                            <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                            </svg>
                                        </button>
                                        <button class="rounded-lg p-2 text-rose-300 transition hover:bg-white/10" title="Delete">
                                            <svg class="h-4 w-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                                            </svg>
                                        </button>
                                    </div>
                                </td>
                            </tr>
                            @empty
                            <tr>
                                <td colspan="6">
                                    <div class="lg-empty">
                                        <div class="mx-auto mb-4 flex h-16 w-16 items-center justify-center rounded-2xl bg-violet-500/10">
                                            <svg class="h-8 w-8 text-violet-300" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                                            </svg>
                                        </div>
                                        <p class="font-medium text-slate-300">No employees found</p>
                                        <p class="mt-1 text-sm text-slate-500">Add your first employee to get started</p>
                                    </div>
                                </td>
                            </tr>
                            @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </main>
</div>

{{-- MODAL ADD EMPLOYEE --}}
<div id="modalAdd" class="hidden fixed inset-0 z-50 flex items-center justify-center modal-overlay">
    <div class="lg-card mx-4 w-full max-w-md p-8">
        <div class="mb-6 flex items-center justify-between">
            <h2 class="text-lg font-bold text-white">Add New Employee</h2>
            <button onclick="document.getElementById('modalAdd').classList.add('hidden')" class="text-slate-400 transition hover:text-white">
                <svg class="h-5 w-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>

        <form action="/employees" method="POST" class="space-y-4">
            @csrf
            <div>
                <label class="lg-label">Full Name</label>
                <input type="text" name="name" placeholder="John Doe" class="lg-input">
            </div>
            <div>
                <label class="lg-label">Email</label>
                <input type="text" name="email" placeholder="john@example.com" class="lg-input">
            </div>
            <div>
                <label class="lg-label">Phone</label>
                <input type="text" name="phone" placeholder="08xxxxxxxxxx" class="lg-input">
            </div>
            <div class="grid grid-cols-2 gap-3">
                <div>
                    <label class="lg-label">Division</label>
                    <select name="division_id" class="lg-select">
                        <option value="">Select...</option>
                        @foreach(\App\Models\Division::all() as $division)
                            <option value="{{ $division->id }}">{{ $division->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div>
                    <label class="lg-label">Shift</label>
                    <select name="shift_id" class="lg-select">
                        <option value="">Select...</option>
                        @foreach(\App\Models\Shift::select('name')->distinct()->get() as $shift)
                            <option value="{{ \App\Models\Shift::where('name', $shift->name)->first()->id }}">{{ $shift->name }}</option>
                        @endforeach
                    </select>
                </div>
            </div>
            <div class="flex gap-3 pt-2">
                <button type="button" onclick="document.getElementById('modalAdd').classList.add('hidden')" class="lg-btn flex-1">
                    Cancel
                </button>
                <button type="submit" class="lg-btn lg-btn-primary flex-1">
                    Add Employee
                </button>
            </div>
        </form>
    </div>
</div>

<script>
function filterTable() {
    const input = document.getElementById('searchInput').value.toLowerCase();
    const rows = document.querySelectorAll('#employeeTable tbody tr');
    rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        row.style.display = text.includes(input) ? '' : 'none';
    });
}
</script>

</body>
</html>