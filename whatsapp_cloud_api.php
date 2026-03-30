<?php
// WhatsApp Cloud API send example
// ENV required:
// WA_PHONE_NUMBER_ID
// WA_ACCESS_TOKEN

declare(strict_types=1);

$phone = '9647XXXXXXXXX';
$message = 'تم تحديث راتبك';

$phoneNumberId = getenv('WA_PHONE_NUMBER_ID');
$token = getenv('WA_ACCESS_TOKEN');

if (!$phoneNumberId || !$token) {
    http_response_code(500);
    echo 'Missing WhatsApp credentials in environment';
    exit;
}

$url = "https://graph.facebook.com/v21.0/{$phoneNumberId}/messages";

$payload = [
    'messaging_product' => 'whatsapp',
    'to' => $phone,
    'type' => 'text',
    'text' => [
        'body' => $message,
    ],
];

$ch = curl_init($url);
curl_setopt_array($ch, [
    CURLOPT_POST => true,
    CURLOPT_HTTPHEADER => [
        'Authorization: Bearer ' . $token,
        'Content-Type: application/json',
    ],
    CURLOPT_POSTFIELDS => json_encode($payload, JSON_UNESCAPED_UNICODE),
    CURLOPT_RETURNTRANSFER => true,
    CURLOPT_TIMEOUT => 20,
]);

$response = curl_exec($ch);
$httpCode = curl_getinfo($ch, CURLINFO_HTTP_CODE);
$error = curl_error($ch);
curl_close($ch);

if ($response === false) {
    http_response_code(500);
    echo 'Curl error: ' . $error;
    exit;
}

http_response_code($httpCode);
header('Content-Type: application/json; charset=utf-8');
echo $response;
