<?php
require __DIR__ . '/../db.php';

function hasColumn(PDO $pdo, string $table, string $column): bool
{
    $stmt = $pdo->query("PRAGMA table_info($table)");
    $rows = $stmt ? $stmt->fetchAll() : [];
    foreach ($rows as $r) {
        if (($r['name'] ?? '') === $column) {
            return true;
        }
    }
    return false;
}

$uid = 'u' . time();
$name = 'Test User ' . $uid;

if (hasColumn($pdo, 'employees', 'position')) {
    $insertEmp = $pdo->prepare("INSERT INTO employees(name, position, department, job_title, phone, username, password_hash, salary, role, is_active) VALUES (:name,:position,:department,:job_title,:phone,:username,:password_hash,:salary,:role,1)");
    $insertEmp->execute([
        'name' => $name,
        'position' => 'Tester',
        'department' => 'QA',
        'job_title' => 'Tester',
        'phone' => '000',
        'username' => $uid,
        'password_hash' => password_hash('pass123', PASSWORD_DEFAULT),
        'salary' => 3000,
        'role' => 'User',
    ]);
} else {
    $insertEmp = $pdo->prepare("INSERT INTO employees(name, department, job_title, phone, username, password_hash, salary, role, is_active) VALUES (:name,:department,:job_title,:phone,:username,:password_hash,:salary,:role,1)");
    $insertEmp->execute([
        'name' => $name,
        'department' => 'QA',
        'job_title' => 'Tester',
        'phone' => '000',
        'username' => $uid,
        'password_hash' => password_hash('pass123', PASSWORD_DEFAULT),
        'salary' => 3000,
        'role' => 'User',
    ]);
}
$empId = (int)$pdo->lastInsertId();

echo 'employee_insert:ok' . PHP_EOL;

$dates = [date('Y-m-01'), date('Y-m-02'), date('Y-m-03'), date('Y-m-04')];
$statuses = ['غائب', 'غائب', 'اجازة', 'اجازة'];
$insAtt = $pdo->prepare("INSERT INTO attendance(employee_id, date, status, note) VALUES (:employee_id,:date,:status,:note)");
for ($i = 0; $i < 4; $i++) {
    $insAtt->execute([
        'employee_id' => $empId,
        'date' => $dates[$i],
        'status' => $statuses[$i],
        'note' => 'test',
    ]);
}

echo 'attendance_insert:ok' . PHP_EOL;

$dupError = false;
try {
    $insAtt->execute([
        'employee_id' => $empId,
        'date' => $dates[0],
        'status' => 'غائب',
        'note' => 'duplicate',
    ]);
} catch (Throwable $e) {
    $dupError = true;
}
echo 'attendance_unique:' . ($dupError ? 'ok' : 'failed') . PHP_EOL;

$month = (int)date('n');
$year = (int)date('Y');
$insAdj = $pdo->prepare("INSERT INTO salary_adjustments(employee_id, month, year, type, amount, note) VALUES (:employee_id,:month,:year,:type,:amount,:note)");
$insAdj->execute(['employee_id' => $empId, 'month' => $month, 'year' => $year, 'type' => 'loan', 'amount' => 100, 'note' => 'loan']);
$insAdj->execute(['employee_id' => $empId, 'month' => $month, 'year' => $year, 'type' => 'deduction', 'amount' => 50, 'note' => 'ded']);
$insAdj->execute(['employee_id' => $empId, 'month' => $month, 'year' => $year, 'type' => 'bonus', 'amount' => 20, 'note' => 'bonus']);
$insAdj->execute(['employee_id' => $empId, 'month' => $month, 'year' => $year, 'type' => 'addition', 'amount' => 30, 'note' => 'add']);

echo 'adjustments_insert:ok' . PHP_EOL;

$daily = 3000 / 30;
$absence = 2;
$leaves = 2;
$deduction = ($absence * $daily) + max(0, $leaves - 2) * $daily + 50;
$net = 3000 - $deduction - 100 + 20 + 30;

$upsert = $pdo->prepare(
    "INSERT INTO salaries(employee_id, month, year, base_salary, deductions, loans, bonuses, additions, net_salary, absence_days, leave_days, daily_salary)
     VALUES (:employee_id,:month,:year,:base_salary,:deductions,:loans,:bonuses,:additions,:net_salary,:absence_days,:leave_days,:daily_salary)
     ON CONFLICT(employee_id, month, year)
     DO UPDATE SET net_salary = excluded.net_salary"
);
$upsert->execute([
    'employee_id' => $empId,
    'month' => $month,
    'year' => $year,
    'base_salary' => 3000,
    'deductions' => $deduction,
    'loans' => 100,
    'bonuses' => 20,
    'additions' => 30,
    'net_salary' => $net,
    'absence_days' => $absence,
    'leave_days' => $leaves,
    'daily_salary' => $daily,
]);

echo 'salary_calc:ok' . PHP_EOL;
echo 'salary_net=' . number_format($net, 2, '.', '') . PHP_EOL;
