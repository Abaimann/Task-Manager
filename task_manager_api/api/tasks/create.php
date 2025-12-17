<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Methods: POST");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

include_once '../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$data = json_decode(file_get_contents("php://input"));

if (!$data) {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Invalid JSON payload"
    ]);
    exit;
}

if (!empty($data->title) && !empty($data->priority)) {

    // 🔹 Convert deadline ISO → MySQL DATETIME
    $deadline = null;
    if (!empty($data->deadline)) {
        $deadline = date('Y-m-d H:i:s', strtotime($data->deadline));
    }

    // 🔹 Boolean → INT
    $is_completed = !empty($data->is_completed) ? 1 : 0;
    $has_reminder = !empty($data->has_reminder) ? 1 : 0;

    try {
        $query = "INSERT INTO tasks 
                  (title, description, deadline, priority, is_completed, has_reminder)
                  VALUES
                  (:title, :description, :deadline, :priority, :is_completed, :has_reminder)";

        $stmt = $db->prepare($query);

        $stmt->bindParam(":title", $data->title);
        $stmt->bindParam(":description", $data->description);
        $stmt->bindParam(":deadline", $deadline);
        $stmt->bindParam(":priority", $data->priority);
        $stmt->bindParam(":is_completed", $is_completed, PDO::PARAM_INT);
        $stmt->bindParam(":has_reminder", $has_reminder, PDO::PARAM_INT);

        $stmt->execute();

        http_response_code(201);
        echo json_encode([
            "success" => true,
            "message" => "Task created successfully.",
            "id" => $db->lastInsertId()
        ]);

    } catch (PDOException $e) {
        http_response_code(500);
        echo json_encode([
            "success" => false,
            "message" => "Database error",
            "error" => $e->getMessage()
        ]);
    }

} else {
    http_response_code(400);
    echo json_encode([
        "success" => false,
        "message" => "Title and priority are required"
    ]);
}
