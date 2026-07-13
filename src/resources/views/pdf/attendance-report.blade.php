<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">

    <style>
        body {
            font-family: DejaVu Sans, sans-serif;
            font-size: 12px;
        }

        h2 {
            text-align: center;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 15px;
        }

        th,
        td {
            border: 1px solid #333;
            padding: 6px;
        }

        th {
            background: #eee;
        }

        .summary {
            margin-bottom: 20px;
        }
    </style>

</head>

<body>

<h2>
    LAPORAN ABSENSI PEGAWAI
</h2>

<p>
Periode:
{{ $startDate }} -
{{ $endDate }}
</p>


<div class="summary">

<h4>Ringkasan</h4>

<table>

<tr>
<td>Total Absensi</td>
<td>{{ $total }}</td>
</tr>

<tr>
<td>Hadir</td>
<td>{{ $hadir }}</td>
</tr>

<tr>
<td>Terlambat</td>
<td>{{ $terlambat }}</td>
</tr>

<tr>
<td>Izin</td>
<td>{{ $izin }}</td>
</tr>

<tr>
<td>Sakit</td>
<td>{{ $sakit }}</td>
</tr>

</table>

</div>



<h4>Detail Absensi</h4>


<table>

<thead>

<tr>

<th>No</th>

<th>Pegawai</th>

<th>Divisi</th>

<th>Shift</th>

<th>Status</th>

<th>Check In</th>

<th>Check Out</th>

<th>Telat</th>

<th>Durasi</th>

</tr>

</thead>


<tbody>


@foreach($attendances as $attendance)

<tr>

<td>
{{ $loop->iteration }}
</td>


<td>
{{ $attendance->employee?->name ?? '-' }}
</td>


<td>
{{ $attendance->employee?->division?->name ?? '-' }}
</td>


<td>
{{ $attendance->shift?->name ?? '-' }}
</td>


<td>
{{ ucfirst($attendance->status) }}
</td>


<td>
{{ $attendance->check_in?->format('d-m-Y H:i') ?? '-' }}
</td>


<td>
{{ $attendance->check_out?->format('d-m-Y H:i') ?? '-' }}
</td>


<td>
{{ $attendance->late_duration }} menit
</td>


<td>
{{ $attendance->work_duration }} menit
</td>


</tr>

@endforeach


</tbody>

</table>


</body>

</html>