<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST, OPTIONS"); // Fixed to POST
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
$secret_key = "your_strong_secret_key_32chars!"; // Match login.php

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

    $data = json_decode(file_get_contents("php://input"));
    if (!empty($data->student_id) && !empty($data->status) && !empty($data->session)) {
        $current_date = date("Y-m-d");

        // Check if attendance already marked
        $stmt = $conn->prepare(
            "SELECT id FROM attendance WHERE student_id = :student_id AND date = :date AND session = :session"
        );
        $stmt->bindParam(":student_id", $data->student_id);
        $stmt->bindParam(":date", $current_date);
        $stmt->bindParam(":session", $data->session);
        $stmt->execute();

        if ($stmt->rowCount() > 0) {
            http_response_code(400);
            echo json_encode(["message" => "Attendance already marked for this session"]);
            exit;
        }

        // Verify student belongs to the in-charge's route
        $stmt = $conn->prepare(
            "SELECT s.id FROM students s
             JOIN stops st ON s.stop_id = st.id
             JOIN route_stops rs ON st.id = rs.stop_id
             WHERE s.id = :student_id AND rs.route_id = :route_id"
        );
        $stmt->bindParam(":student_id", $data->student_id);
        $stmt->bindParam(":route_id", $route_id);
        $stmt->execute();

        if ($stmt->rowCount() == 0) {
            http_response_code(403);
            echo json_encode(["message" => "Student not on this in-charge's route"]);
            exit;
        }

        // Mark attendance
        $stmt = $conn->prepare(
            "INSERT INTO attendance (student_id, date, time, status, session, marked_by) 
             VALUES (:student_id, :date, NOW(), :status, :session, :marked_by)"
        );
        $stmt->bindParam(":student_id", $data->student_id);
        $stmt->bindParam(":date", $current_date);
        $stmt->bindParam(":status", $data->status);
        $stmt->bindParam(":session", $data->session);
        $stmt->bindParam(":marked_by", $user_id);

        if ($stmt->execute()) {
            http_response_code(201);
            echo json_encode(["message" => "Attendance marked successfully"]);
        } else {
            http_response_code(503);
            echo json_encode(["message" => "Unable to mark attendance"]);
        }
    } else {
        http_response_code(400);
        echo json_encode(["message" => "Incomplete data"]);
    }
} catch (Exception $e) {
    http_response_code(401);
    echo json_encode(["message" => "Invalid token: " . $e->getMessage()]);
}
?>