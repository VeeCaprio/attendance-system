<?php

namespace App\Http\Controllers;

use App\Models\Employee;
use App\Models\PermissionRequest;
use Illuminate\Http\Request;

class UserPermissionRequestController extends Controller
{
    public function create()
    {
        return view('user.permission-request');
    }

    public function store(Request $request)
    {
        $request->validate([
            'type' => ['required', 'in:izin,sakit'],
            'date' => ['required', 'date'],
            'reason' => ['required', 'string', 'max:1000'],
        ]);

        $employee = Employee::query()
            ->where('user_id', auth()->id())
            ->orWhere('email', auth()->user()->email)
            ->first();

        if (! $employee) {
            return back()->with('error', 'Data pegawai tidak ditemukan. Hubungi admin.');
        }

        PermissionRequest::create([
            'user_id' => auth()->id(),
            'employee_id' => $employee->id,
            'type' => $request->type,
            'date' => $request->date,
            'reason' => $request->reason,
            'status' => 'pending',
        ]);

        return redirect()
            ->route('absen')
            ->with('success', 'Pengajuan izin/sakit berhasil dikirim dan menunggu approval admin.');
    }

    public function history()
{
    $employee = \App\Models\Employee::query()
        ->where('user_id', auth()->id())
        ->orWhere('email', auth()->user()->email)
        ->first();

    $permissionRequests = \App\Models\PermissionRequest::query()
        ->where('employee_id', $employee?->id)
        ->latest()
        ->get();

    return view('user.permission-history', compact('permissionRequests'));
}
}