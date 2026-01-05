<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS"); // Adjust for GET where needed
header("Access-Control-Allow-Headers: Authorization, Content-Type");

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require '../vendor/autoload.php';
use \Firebase\JWT\JWT;

include_once '../config/database.php';

$db = new Database();
$conn = $db->getConnection();
$secret_key = "your_strong_secret_key_32chars!";

$headers = apache_request_headers();
if (!isset($headers['Authorization'])) {
    http_response_code(401);
    echo json_encode(["message" => "Authorization token required"]);
    exit;
}

$jwt = str_replace("Bearer ", "", $headers['Authorization']);
try {
    $decoded = JWT::decode($jwt, new \Firebase\JWT\Key($secret_key, 'HS256'));
    $role = $decoded->data->role;

    if ($role !== 'admin') {
        http_response_code(403);
        echo json_encode(["message" => "Access denied: Not an Admin"]);
        exit;
    }

    $stmt = $conn->prepare("SELECT id, route_name FROM routes");
    $stmt->execute();
    $routes = $stmt->fetchAll(PDO::FETCH_ASSOC);

    http_response_code(200);
    echo json_encode($routes);
} catch (Exception $e) {
    http_response_code(401);
    echo json_encode(["message" => "Invalid token: " . $e->getMessage()]);
}
?>