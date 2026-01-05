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
$secret_key = "your_strong_secret_key_32chars!"; // Match other APIs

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
    $route_id = $decoded->data->route_id;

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

    $date = $_GET['date'] ?? date("Y-m-d"); // Default to today if no date provided

    $stmt = $conn->prepare(
        "SELECT a.id, a.student_id, s.name, s.roll_no, a.date, a.time, a.status, a.session
         FROM attendance a
         JOIN students s ON a.student_id = s.id
         JOIN stops st ON s.stop_id = st.id
         JOIN route_stops rs ON st.id = rs.stop_id
         WHERE rs.route_id = :route_id AND a.date = :date"
    );
    $stmt->bindParam(":route_id", $route_id);
    $stmt->bindParam(":date", $date);
    $stmt->execute();

    $attendance = $stmt->fetchAll(PDO::FETCH_ASSOC);
    http_response_code(200);
    echo json_encode($attendance);
} catch (Exception $e) {
    http_response_code(401);
    echo json_encode(["message" => "Invalid token: " . $e->getMessage()]);
}
?>