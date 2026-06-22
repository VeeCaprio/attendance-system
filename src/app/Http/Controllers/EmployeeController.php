<?php

namespace App\Http\Controllers;

use App\Models\User;

class EmployeeController extends Controller
{
    public function index()
    {
        $employees = User::all();

        return view('employees.index', compact('employees'));
    }
}