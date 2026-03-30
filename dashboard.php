<?php
// Simple dashboard stats endpoint + Chart.js view
declare(strict_types=1);

$server = 'localhost';
$db = 'RestaurantDB';
$user = 'sa';
$pass = 'YourStrongPassword';

try {
    $pdo = new PDO("sqlsrv:Server=$server;Database=$db", $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);

    $employeeCount = (int)$pdo->query('SELECT COUNT(*) FROM Employees WHERE IsActive = 1')->fetchColumn();
    $totalSalary = (float)$pdo->query('SELECT ISNULL(SUM(Salary),0) FROM Employees WHERE IsActive = 1')->fetchColumn();
    $netProfit = (float)$pdo->query('SELECT ISNULL(SUM(Profit),0) FROM DailyAccounts')->fetchColumn();
} catch (Throwable $e) {
    http_response_code(500);
    echo 'Database error';
    exit;
}
?>
<!doctype html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width,initial-scale=1">
  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.rtl.min.css" rel="stylesheet">
  <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.2"></script>
  <title>Dashboard</title>
</head>
<body class="bg-light">
  <div class="container py-4">
    <div class="row g-3 mb-4">
      <div class="col-12 col-md-4"><div class="card shadow-sm"><div class="card-body"><h6>عدد الموظفين</h6><h3><?= $employeeCount ?></h3></div></div></div>
      <div class="col-12 col-md-4"><div class="card shadow-sm"><div class="card-body"><h6>مجموع الرواتب</h6><h3><?= number_format($totalSalary,2) ?></h3></div></div></div>
      <div class="col-12 col-md-4"><div class="card shadow-sm"><div class="card-body"><h6>صافي الأرباح</h6><h3><?= number_format($netProfit,2) ?></h3></div></div></div>
    </div>

    <div class="card shadow-sm">
      <div class="card-header">ملخص مالي</div>
      <div class="card-body"><canvas id="kpiChart" height="100"></canvas></div>
    </div>
  </div>

  <script>
    const ctx = document.getElementById('kpiChart');
    new Chart(ctx, {
      type: 'bar',
      data: {
        labels: ['الرواتب', 'الأرباح'],
        datasets: [{
          label: 'القيمة',
          data: [<?= json_encode($totalSalary) ?>, <?= json_encode($netProfit) ?>],
          backgroundColor: ['#0d6efd', '#198754']
        }]
      },
      options: { responsive: true }
    });
  </script>
</body>
</html>
