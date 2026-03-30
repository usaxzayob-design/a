<?php
// Secure attendance endpoint (PHP + Bootstrap ready)
declare(strict_types=1);

$server = 'localhost';
$db = 'RestaurantDB';
$user = 'sa';
$pass = 'YourStrongPassword';

$employeeId = filter_input(INPUT_GET, 'id', FILTER_VALIDATE_INT);
if (!$employeeId) {
    http_response_code(400);
    echo 'Invalid employee id';
    exit;
}

try {
    $pdo = new PDO("sqlsrv:Server=$server;Database=$db", $user, $pass, [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
    ]);

    $stmt = $pdo->prepare('SELECT [Date], [Status] FROM Attendance WHERE EmployeeId = :id ORDER BY [Date] DESC');
    $stmt->execute([':id' => $employeeId]);
    $rows = $stmt->fetchAll();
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
  <title>الحضور</title>
</head>
<body class="bg-light">
  <div class="container py-4">
    <div class="card shadow-sm">
      <div class="card-header">سجل الحضور</div>
      <div class="card-body p-0">
        <table class="table table-striped mb-0">
          <thead><tr><th>التاريخ</th><th>الحالة</th></tr></thead>
          <tbody>
          <?php foreach ($rows as $row): ?>
            <tr>
              <td><?= htmlspecialchars((string)$row['Date']) ?></td>
              <td><?= htmlspecialchars((string)$row['Status']) ?></td>
            </tr>
          <?php endforeach; ?>
          </tbody>
        </table>
      </div>
    </div>
  </div>
</body>
</html>
