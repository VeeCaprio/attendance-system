<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8">
    <title>Laporan Absensi</title>
    <style>
        body { font-family: DejaVu Sans, sans-serif; font-size: 12px; }
        table { width: 100%; border-collapse: collapse; margin-top: 16px; }
        th, td { border: 1px solid #333; padding: 8px; text-align: left; }
        th { background: #eee; }
    </style>
</head>
<body>
    <h2>Laporan Absensi</h2>
    <p>Bulan: {{ $month }} / Tahun: {{ $year }}</p>

    <table>
        <thead>
            <tr>
                <th>Pegawai</th>
                <th>Hadir</th>
                <th>Terlambat</th>
                <th>Cuti</th>
                <th>Izin</th>
                <th>Sakit</th>
            </tr>
        </thead>
        <tbody>
            @foreach ($report as $employee)
                <tr>
                    <td>{{ $employee->name }}</td>
                    <td>{{ $employee->hadir_count }}</td>
                    <td>{{ $employee->terlambat_count }}</td>
                    <td>{{ $employee->cuti_count }}</td>
                    <td>{{ $employee->izin_count }}</td>
                    <td>{{ $employee->sakit_count }}</td>
                </tr>
            @endforeach
        </tbody>
    </table>
</body>
</html>