<?php
// Twilio WhatsApp send example
// Install first: composer require twilio/sdk

declare(strict_types=1);

require __DIR__ . '/vendor/autoload.php';

use Twilio\Rest\Client;

$sid = getenv('TWILIO_ACCOUNT_SID');
$token = getenv('TWILIO_AUTH_TOKEN');
$from = getenv('TWILIO_WHATSAPP_FROM'); // example: whatsapp:+14155238886
$to = 'whatsapp:+9647XXXXXXXXX';
$body = 'تم تحديث راتبك';

if (!$sid || !$token || !$from) {
    http_response_code(500);
    echo 'Missing Twilio credentials';
    exit;
}

$client = new Client($sid, $token);
$message = $client->messages->create($to, [
    'from' => $from,
    'body' => $body,
]);

header('Content-Type: application/json; charset=utf-8');
echo json_encode([
    'sid' => $message->sid,
    'status' => $message->status,
], JSON_UNESCAPED_UNICODE | JSON_PRETTY_PRINT);
