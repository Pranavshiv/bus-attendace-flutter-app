<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: GET, OPTIONS");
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
    $user_id = $decoded->data->id;
    $role = $decoded->data->role;
    $route_id = $_GET['route_id'] ?? $decoded->data->route_id;

    if ($role !== 'incharge') {
        http_response_code(403);
        echo json_encode(["message" => "Access denied: Not a Bus In-Charge"]);
        exit;
    }

    if (!$route_id) {
        http_response_code(403);
        echo json_encode(["message" => "No route assigned to this in-charge"]);
        exit;
    }

    $stmt = $conn->prepare(
        "SELECT s.id, s.name, s.roll_no, s.stop_id
         FROM students s
         JOIN stops st ON s.stop_id = st.id
         JOIN route_stops rs ON st.id = rs.stop_id
         WHERE rs.route_id = :route_id"
    );
    $stmt->bindParam(":route_id", $route_id);
    $stmt->execute();

    $students = $stmt->fetchAll(PDO::FETCH_ASSOC);
    if (empty($students)) {
        http_response_code(404);
        echo json_encode(["message" => "No students found for this route"]);
    } else {
        http_response_code(200);
        echo json_encode($students);
    }
} catch (Exception $e) {
    http_response_code(401);
    echo json_encode(["message" => "Invalid token: " . $e->getMessage()]);
}
?>