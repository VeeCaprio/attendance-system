<?php

namespace App\Http\Controllers;

use App\Models\Employee;
use App\Models\LeaveRequest;
use Illuminate\Http\Request;

class UserLeaveRequestController extends Controller
{
    public function create()
    {
        return view('user.leave-request');
    }

    public function store(Request $request)
    {
        $request->validate([
            'start_date' => ['required', 'date'],
            'end_date' => ['required', 'date', 'after_or_equal:start_date'],
            'reason' => ['required', 'string', 'max:1000'],
        ]);

        $employee = Employee::query()
            ->where('user_id', auth()->id())
            ->orWhere('email', auth()->user()->email)
            ->first();

        if (! $employee) {
            return back()->with('error', 'Data pegawai tidak ditemukan. Hubungi admin.');
        }

        LeaveRequest::create([
            'user_id' => auth()->id(),
            'employee_id' => $employee->id,
            'start_date' => $request->start_date,
            'end_date' => $request->end_date,
            'reason' => $request->reason,
            'status' => 'pending',
        ]);

        return redirect()
            ->route('absen')
            ->with('success', 'Pengajuan cuti berhasil dikirim dan menunggu approval admin.');
    }

    public function history()
{
    $employee = \App\Models\Employee::query()
        ->where('user_id', auth()->id())
        ->orWhere('email', auth()->user()->email)
        ->first();

    $leaveRequests = \App\Models\LeaveRequest::query()
        ->where('employee_id', $employee?->id)
        ->latest()
        ->get();

    return view('user.leave-history', compact('leaveRequests'));
}
}