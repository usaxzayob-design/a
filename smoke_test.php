<?php
require __DIR__ . '/../db.php';

$tables = [
    'employees', 'attendance', 'salaries', 'salary_adjustments',
    'restaurants', 'dailyfinance', 'general_expenses',
    'debts', 'debt_payments', 'archive', 'settings',
    'notifications', 'backup_logs'
];

$allOk = true;
foreach ($tables as $t) {
    $stmt = $pdo->prepare("SELECT COUNT(*) FROM sqlite_master WHERE type='table' AND name=:n");
    $stmt->execute(['n' => $t]);
    $ok = (int)$stmt->fetchColumn() > 0;
    echo $t . ':' . ($ok ? 'ok' : 'missing') . PHP_EOL;
    if (!$ok) {
        $allOk = false;
    }
}

$admin = $pdo->prepare("SELECT COUNT(*) FROM employees WHERE username='admin'");
$admin->execute();
$hasAdmin = (int)$admin->fetchColumn() > 0;
echo 'admin_user:' . ($hasAdmin ? 'ok' : 'missing') . PHP_EOL;

exit(($allOk && $hasAdmin) ? 0 : 1);
