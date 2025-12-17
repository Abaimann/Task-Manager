<?php
header("Access-Control-Allow-Origin: *");
header("Content-Type: application/json; charset=UTF-8");

include_once '../../config/database.php';

$database = new Database();
$db = $database->getConnection();

$query = "SELECT 
            id,
            title,
            description,
            deadline,
            priority,
            is_completed,
            has_reminder,
            created_at,
            updated_at
          FROM tasks
          ORDER BY 
            is_completed ASC,
            CASE priority
                WHEN 'high' THEN 1
                WHEN 'medium' THEN 2
                WHEN 'low' THEN 3
            END,
            deadline ASC";

$stmt = $db->prepare($query);
$stmt->execute();

$tasks_arr = array();
$tasks_arr["success"] = true;
$tasks_arr["data"] = array();

while ($row = $stmt->fetch(PDO::FETCH_ASSOC)) {
    extract($row);
    
    $task_item = array(
        "id" => $id,
        "title" => $title,
        "description" => $description,
        "deadline" => $deadline,
        "priority" => $priority,
        "is_completed" => (bool)$is_completed,
        "has_reminder" => (bool)$has_reminder,
        "created_at" => $created_at,
        "updated_at" => $updated_at
    );

    array_push($tasks_arr["data"], $task_item);
}

if (count($tasks_arr["data"]) > 0) {
    http_response_code(200);
    echo json_encode($tasks_arr);
} else {
    http_response_code(200);
    echo json_encode([
        "success" => true,
        "data" => [],
        "message" => "No tasks found."
    ]);
}
?>