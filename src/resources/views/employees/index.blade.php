<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Employees · AttendanceSys</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        body { font-family: 'Inter', sans-serif; }
        .glass { background: rgba(255,255,255,0.05); backdrop-filter: blur(12px); border: 1px solid rgba(255,255,255,0.08); }
        .glass-hover:hover { background: rgba(255,255,255,0.08); transition: all 0.2s; }
        .btn-primary { background: linear-gradient(135deg, #6366f1, #8b5cf6); transition: all 0.2s; }
        .btn-primary:hover { transform: translateY(-1px); box-shadow: 0 8px 25px rgba(99,102,241,0.4); }
        .row-hover:hover { background: rgba(255,255,255,0.04); transition: all 0.15s; }
        input[type="text"], input[type="search"] { background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); color: white; }
        input[type="text"]:focus, input[type="search"]:focus { outline: none; border-color: rgba(99,102,241,0.5); background: rgba(255,255,255,0.08); }
        input::placeholder { color: rgba(255,255,255,0.3); }
        .modal-overlay { background: rgba(0,0,0,0.7); backdrop-filter: blur(4px); }
        select { background: rgba(255,255,255,0.05); border: 1px solid rgba(255,255,255,0.1); color: white; }
        select option { background: #1e1b4b; color: white; }
    </style>
</head>

<body class="min-h-screen text-white" style="background: linear-gradient(135deg, #0f0c29, #1a1a4e, #24243e);">

<div class="flex min-h-screen">

    {{-- SIDEBAR --}}
    <div class="w-64 min-h-screen glass p-6 flex flex-col" style="border-right: 1px solid rgba(255,255,255,0.08);">
        <div class="mb-10">
            <div class="flex items-center gap-3">
                <div class="w-9 h-9 rounded-xl flex items-center justify-center" style="background: linear-gradient(135deg, #6366f1, #8b5cf6);">
                    <svg class="w-5 h-5 text-white" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/>
                    </svg>
                </div>
                <div>
                    <h1 class="text-sm font-bold text-white">AttendanceSys</h1>
                    <p class="text-xs text-gray-400">v1.0</p>
                </div>
            </div>
        </div>

        <div class="glass rounded-xl p-3 mb-8">
            <div class="flex items-center gap-3">
                <div class="w-9 h-9 rounded-full flex items-center justify-center text-sm font-bold" style="background: linear-gradient(135deg, #6366f1, #8b5cf6);">
                    {{ strtoupper(substr(auth()->user()->name, 0, 1)) }}
                </div>
                <div>
                    <p class="text-sm font-medium text-white">{{ auth()->user()->name }}</p>
                    <p class="text-xs text-gray-400">Employee</p>
                </div>
            </div>
        </div>

        <nav class="space-y-1 flex-1">
            <a href="/absen" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-gray-400 glass-hover">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 5H7a2 2 0 00-2 2v10a2 2 0 002 2h8a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/>
                </svg>
                Attendance
            </a>
            <a href="/employees" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium" style="background: rgba(99,102,241,0.2); color: #a5b4fc;">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                </svg>
                Employees
            </a>
            <a href="#" class="flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-gray-400 glass-hover">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"/>
                </svg>
                Reports
            </a>
        </nav>

        <form action="{{ route('logout') }}" method="POST" class="mt-4">
            @csrf
            <button class="w-full flex items-center gap-3 px-3 py-2.5 rounded-xl text-sm font-medium text-red-400 glass-hover">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"/>
                </svg>
                Logout
            </button>
        </form>
    </div>

    {{-- MAIN --}}
    <div class="flex-1 p-8">

        {{-- HEADER --}}
        <div class="flex justify-between items-start mb-8">
            <div>
                <h1 class="text-2xl font-bold text-white">Employees</h1>
                <p class="text-gray-400 text-sm mt-1">Manage your team members</p>
            </div>
            <button onclick="document.getElementById('modalAdd').classList.remove('hidden')"
                class="btn-primary text-white text-sm font-medium px-5 py-2.5 rounded-xl flex items-center gap-2">
                <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 4v16m8-8H4"/>
                </svg>
                Add Employee
            </button>
        </div>

        {{-- FLASH --}}
        @if(session('success'))
        <div class="mb-6 flex items-center gap-3 px-4 py-3 rounded-xl text-sm" style="background: rgba(34,197,94,0.15); border: 1px solid rgba(34,197,94,0.3); color: #86efac;">
            <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"/></svg>
            {{ session('success') }}
        </div>
        @endif

        {{-- STATS --}}
        <div class="grid grid-cols-3 gap-4 mb-8">
            <div class="glass rounded-2xl p-5">
                <p class="text-xs text-gray-400 uppercase tracking-wider mb-2">Total Employees</p>
                <h2 class="text-3xl font-bold text-white">{{ $employees->count() }}</h2>
            </div>
            <div class="glass rounded-2xl p-5">
                <p class="text-xs text-gray-400 uppercase tracking-wider mb-2">Active</p>
                <h2 class="text-3xl font-bold text-green-400">{{ $employees->where('is_active', true)->count() }}</h2>
            </div>
            <div class="glass rounded-2xl p-5">
                <p class="text-xs text-gray-400 uppercase tracking-wider mb-2">Inactive</p>
                <h2 class="text-3xl font-bold text-red-400">{{ $employees->where('is_active', false)->count() }}</h2>
            </div>
        </div>

        {{-- SEARCH --}}
        <div class="glass rounded-2xl p-4 mb-4 flex items-center gap-3">
            <svg class="w-4 h-4 text-gray-400 flex-shrink-0" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M21 21l-6-6m2-5a7 7 0 11-14 0 7 7 0 0114 0z"/>
            </svg>
            <input type="search" id="searchInput" placeholder="Search employees..." class="flex-1 bg-transparent text-sm py-1 rounded-lg" onkeyup="filterTable()">
        </div>

        {{-- TABLE --}}
        <div class="glass rounded-2xl overflow-hidden">
            <table class="w-full" id="employeeTable">
                <thead>
                    <tr style="border-bottom: 1px solid rgba(255,255,255,0.08);">
                        <th class="px-6 py-4 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Employee</th>
                        <th class="px-6 py-4 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Division</th>
                        <th class="px-6 py-4 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Shift</th>
                        <th class="px-6 py-4 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Status</th>
                        <th class="px-6 py-4 text-left text-xs font-medium text-gray-400 uppercase tracking-wider">Join Date</th>
                        <th class="px-6 py-4 text-right text-xs font-medium text-gray-400 uppercase tracking-wider">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($employees as $employee)
                    <tr class="row-hover" style="border-bottom: 1px solid rgba(255,255,255,0.05);">
                        <td class="px-6 py-4">
                            <div class="flex items-center gap-3">
                                <div class="w-9 h-9 rounded-full flex items-center justify-center text-sm font-bold flex-shrink-0" style="background: linear-gradient(135deg, #6366f1, #8b5cf6);">
                                    {{ strtoupper(substr($employee->name, 0, 1)) }}
                                </div>
                                <div>
                                    <p class="text-sm font-medium text-white">{{ $employee->name }}</p>
                                    <p class="text-xs text-gray-400">{{ $employee->email }}</p>
                                </div>
                            </div>
                        </td>
                        <td class="px-6 py-4">
                            <span class="text-sm text-gray-300">{{ $employee->division->name ?? '-' }}</span>
                        </td>
                        <td class="px-6 py-4">
                            <span class="text-xs px-2 py-1 rounded-full" style="background: rgba(99,102,241,0.2); color: #a5b4fc;">
                                {{ $employee->shift->name ?? '-' }}
                            </span>
                        </td>
                        <td class="px-6 py-4">
                            @if($employee->is_active)
                                <span class="text-xs px-2 py-1 rounded-full font-medium" style="background: rgba(34,197,94,0.2); color: #86efac;">● Active</span>
                            @else
                                <span class="text-xs px-2 py-1 rounded-full font-medium" style="background: rgba(239,68,68,0.2); color: #fca5a5;">● Inactive</span>
                            @endif
                        </td>
                        <td class="px-6 py-4 text-sm text-gray-400">
                            {{ $employee->join_date ? $employee->join_date->format('d M Y') : '-' }}
                        </td>
                        <td class="px-6 py-4 text-right">
                            <div class="flex items-center justify-end gap-2">
                                <button class="p-2 rounded-lg text-blue-400 glass-hover" title="View">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/>
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/>
                                    </svg>
                                </button>
                                <button class="p-2 rounded-lg text-yellow-400 glass-hover" title="Edit">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z"/>
                                    </svg>
                                </button>
                                <button class="p-2 rounded-lg text-red-400 glass-hover" title="Delete">
                                    <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                        <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"/>
                                    </svg>
                                </button>
                            </div>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="6" class="px-6 py-16 text-center">
                            <div class="w-16 h-16 rounded-2xl flex items-center justify-center mx-auto mb-4" style="background: rgba(99,102,241,0.1);">
                                <svg class="w-8 h-8 text-indigo-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                                </svg>
                            </div>
                            <p class="text-gray-400 font-medium">No employees found</p>
                            <p class="text-gray-500 text-sm mt-1">Add your first employee to get started</p>
                        </td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>

{{-- MODAL ADD EMPLOYEE --}}
<div id="modalAdd" class="hidden fixed inset-0 z-50 flex items-center justify-center modal-overlay">
    <div class="glass rounded-2xl p-8 w-full max-w-md mx-4" style="border: 1px solid rgba(255,255,255,0.15);">
        <div class="flex items-center justify-between mb-6">
            <h2 class="text-lg font-bold text-white">Add New Employee</h2>
            <button onclick="document.getElementById('modalAdd').classList.add('hidden')" class="text-gray-400 hover:text-white">
                <svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12"/>
                </svg>
            </button>
        </div>

        <form action="/employees" method="POST" class="space-y-4">
            @csrf
            <div>
                <label class="block text-xs text-gray-400 mb-1.5">Full Name</label>
                <input type="text" name="name" placeholder="John Doe" class="w-full px-4 py-2.5 rounded-xl text-sm">
            </div>
            <div>
                <label class="block text-xs text-gray-400 mb-1.5">Email</label>
                <input type="text" name="email" placeholder="john@example.com" class="w-full px-4 py-2.5 rounded-xl text-sm">
            </div>
            <div>
                <label class="block text-xs text-gray-400 mb-1.5">Phone</label>
                <input type="text" name="phone" placeholder="08xxxxxxxxxx" class="w-full px-4 py-2.5 rounded-xl text-sm">
            </div>
            <div class="grid grid-cols-2 gap-3">
                <div>
                    <label class="block text-xs text-gray-400 mb-1.5">Division</label>
                    <select name="division_id" class="w-full px-4 py-2.5 rounded-xl text-sm">
                        <option value="">Select...</option>
                        @foreach(\App\Models\Division::all() as $division)
                            <option value="{{ $division->id }}">{{ $division->name }}</option>
                        @endforeach
                    </select>
                </div>
                <div>
                    <label class="block text-xs text-gray-400 mb-1.5">Shift</label>
                    <select name="shift_id" class="w-full px-4 py-2.5 rounded-xl text-sm">
                        <option value="">Select...</option>
                        @foreach(\App\Models\Shift::select('name')->distinct()->get() as $shift)
                            <option value="{{ \App\Models\Shift::where('name', $shift->name)->first()->id }}">{{ $shift->name }}</option>
                        @endforeach
                    </select>
                </div>
            </div>
            <div class="flex gap-3 pt-2">
                <button type="button" onclick="document.getElementById('modalAdd').classList.add('hidden')"
                    class="flex-1 px-4 py-2.5 rounded-xl text-sm font-medium text-gray-400 glass-hover" style="border: 1px solid rgba(255,255,255,0.1);">
                    Cancel
                </button>
                <button type="submit" class="flex-1 btn-primary px-4 py-2.5 rounded-xl text-sm font-medium text-white">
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