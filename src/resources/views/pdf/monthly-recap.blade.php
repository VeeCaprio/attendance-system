<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">

    <style>
        body {
            font-family: DejaVu Sans, sans-serif;
            font-size: 11px;
        }

        h2 {
            text-align: center;
            margin-bottom: 4px;
        }

        .period {
            text-align: center;
            margin-bottom: 16px;
            color: #444;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 12px;
        }

        th,
        td {
            border: 1px solid #444;
            padding: 5px;
        }

        th {
            background: #eee;
        }

        .summary {
            margin-top: 10px;
        }

        .text-right {
            text-align: right;
        }
    </style>
</head>

<body>
    <h2>REKAP ABSENSI BULANAN</h2>
    <div class="period">
        Periode {{ $recap['period']['start'] }} s.d. {{ $recap['period']['end'] }}
        &middot; {{ $recap['working_days'] }} hari kerja
    </div>

    <table class="summary">
        <tr>
            <th>Karyawan Aktif</th>
            <th>Total Hadir</th>
            <th>Total Terlambat</th>
            <th>Total Cuti</th>
            <th>Total Izin/Sakit</th>
            <th>Total Alpha</th>
        </tr>
        <tr>
            <td>{{ $recap['totals']['employees'] }}</td>
            <td>{{ $recap['totals']['present'] }}</td>
            <td>{{ $recap['totals']['late'] }}</td>
            <td>{{ $recap['totals']['leave'] }}</td>
            <td>{{ $recap['totals']['permission'] }}</td>
            <td>{{ $recap['totals']['absent'] }}</td>
        </tr>
    </table>

    <table>
        <thead>
            <tr>
                <th>No</th>
                <th>Pegawai</th>
                <th>Divisi</th>
                <th>Hadir</th>
                <th>Terlambat</th>
                <th>Cuti</th>
                <th>Izin/Sakit</th>
                <th>Alpha</th>
                <th>Jam Kerja</th>
                <th>Kehadiran</th>
            </tr>
        </thead>
        <tbody>
            @forelse ($recap['employees'] as $row)
                <tr>
                    <td>{{ $loop->iteration }}</td>
                    <td>{{ $row['name'] }}</td>
                    <td>{{ $row['division'] ?? '-' }}</td>
                    <td class="text-right">{{ $row['present'] }}</td>
                    <td class="text-right">{{ $row['late'] }}</td>
                    <td class="text-right">{{ $row['leave'] }}</td>
                    <td class="text-right">{{ $row['permission'] }}</td>
                    <td class="text-right">{{ $row['absent'] }}</td>
                    <td class="text-right">{{ round($row['work_minutes'] / 60, 1) }}</td>
                    <td class="text-right">{{ $row['attendance_rate'] }}%</td>
                </tr>
            @empty
                <tr>
                    <td colspan="10" style="text-align:center">Belum ada data laporan.</td>
                </tr>
            @endforelse
        </tbody>
    </table>
</body>

</html>
