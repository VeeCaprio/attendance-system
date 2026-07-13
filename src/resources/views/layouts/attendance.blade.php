<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">

<meta name="viewport" content="width=device-width, initial-scale=1.0">


<title>
AttendanceSys
</title>


@vite([
'resources/css/app.css',
'resources/js/app.js'
])


</head>


<body class="bg-gray-100 text-gray-900">


<div class="min-h-screen flex">



{{-- SIDEBAR --}}

<aside class="w-72 bg-[#111827] text-white flex flex-col">


{{-- LOGO --}}

<div class="p-6 border-b border-white/10">


<div class="flex items-center gap-3">


<div class="h-10 w-10 rounded-xl bg-indigo-600 flex items-center justify-center font-bold">

A

</div>


<div>

<h1 class="font-bold text-lg">
AttendanceSys
</h1>


<p class="text-xs text-gray-400">
Employee Portal
</p>


</div>


</div>


</div>






{{-- USER PROFILE --}}

<div class="p-6">


<div class="rounded-2xl bg-white/10 p-4">


<div class="flex items-center gap-3">


<div class="h-11 w-11 rounded-full bg-indigo-500 flex items-center justify-center font-bold">

{{ strtoupper(substr(auth()->user()->name,0,1)) }}

</div>



<div>


<p class="font-semibold">

{{ auth()->user()->name }}

</p>


<p class="text-xs text-gray-400">

Employee

</p>


</div>



</div>


</div>


</div>








{{-- MENU --}}

<nav class="px-4 space-y-2">


<a href="{{ route('absen') }}"
class="flex items-center gap-3 px-4 py-3 rounded-xl bg-indigo-600">


<span>
⌂
</span>


Dashboard


</a>





<a href="{{ route('attendance.history') }}"
class="flex items-center gap-3 px-4 py-3 rounded-xl hover:bg-white/10 text-gray-300">


<span>
◷
</span>


Attendance


</a>





<a href="{{ route('user.leave.create') }}"
class="flex items-center gap-3 px-4 py-3 rounded-xl hover:bg-white/10 text-gray-300">


<span>
▣
</span>


Leave


</a>





<a href="{{ route('user.permission.create') }}"
class="flex items-center gap-3 px-4 py-3 rounded-xl hover:bg-white/10 text-gray-300">


<span>
♥
</span>


Permission


</a>





<a href="{{ route('profile.edit') }}"
class="flex items-center gap-3 px-4 py-3 rounded-xl hover:bg-white/10 text-gray-300">


<span>
⚙
</span>


Profile


</a>



</nav>






<div class="mt-auto p-6">


<form method="POST"
action="{{ route('logout') }}">

@csrf


<button
class="w-full rounded-xl bg-red-500/20 text-red-300 py-3">


Logout


</button>


</form>


</div>



</aside>









{{-- RIGHT AREA --}}

<div class="flex-1 flex flex-col">





{{-- HEADER --}}

<header class="h-20 bg-white border-b flex items-center justify-between px-8">


<div>


<p class="text-sm text-gray-500">

{{ now()->format('l, d F Y') }}

</p>


</div>




<div class="flex items-center gap-4">


<div class="text-right">


<p class="font-semibold">

{{ auth()->user()->name }}

</p>


<p class="text-xs text-gray-500">

Employee

</p>


</div>



<div class="h-10 w-10 rounded-full bg-indigo-100 flex items-center justify-center font-bold text-indigo-600">

{{ strtoupper(substr(auth()->user()->name,0,1)) }}

</div>



</div>


</header>









{{-- CONTENT --}}

<main class="flex-1 p-8 overflow-y-auto">


{{ $slot }}


</main>





</div>



</div>



</body>

</html>