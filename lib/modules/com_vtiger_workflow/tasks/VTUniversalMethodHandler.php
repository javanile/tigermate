<?php
/**
 * Universal workflow method handlers.
 * Register with: $emm->addEntityMethod('*', 'MethodName', 'modules/com_vtiger_workflow/tasks/VTUniversalMethodHandler.php', 'function_name');
 * Each function can optionally define a companion function_fields() that returns input field definitions.
 */

// --- TestUniversalMethod ---

function VTEntityMethodTask_testUniversal($entityData, $params = array()) {
    $moduleName = $entityData->getModuleName();
    $recordId   = $entityData->getId();
    $email      = isset($params['email']) ? $params['email'] : '';
    $message    = isset($params['message']) ? $params['message'] : '';
    error_log("[TestUniversalMethod] module={$moduleName} id={$recordId} email={$email} message={$message}");
}

function VTEntityMethodTask_testUniversal_fields() {
    return array(
        array('name' => 'email',   'label' => 'Email Address'),
        array('name' => 'message', 'label' => 'Message'),
    );
}

// --- SecondTestMethod ---

function VTEntityMethodTask_secondTest($entityData, $params = array()) {
    $moduleName    = $entityData->getModuleName();
    $recordId      = $entityData->getId();
    $targetStatus  = isset($params['target_status']) ? $params['target_status'] : '';
    error_log("[SecondTestMethod] module={$moduleName} id={$recordId} target_status={$targetStatus}");
}

function VTEntityMethodTask_secondTest_fields() {
    return array(
        array('name' => 'target_status', 'label' => 'Target Status'),
    );
}

// --- DeleteRecordByModuleAndTitle ---
// Soft-deletes (moves to recycle bin) every record of the given module whose
// main field / display label equals the provided title.

function VTEntityMethodTask_deleteRecordByModuleAndTitle($entityData, $params = array()) {
    $adb = PearDatabase::getInstance();

    $moduleName = isset($params['module']) ? trim($params['module']) : '';
    $title      = isset($params['title'])  ? trim($params['title'])  : '';

    if ($moduleName === '' || $title === '') {
        error_log("[deleteRecordByModuleAndTitle] missing module or title (module={$moduleName} title={$title})");
        return;
    }

    // vtiger_crmentity.label holds the record's display label (the main field).
    $result = $adb->pquery(
        'SELECT crmid FROM vtiger_crmentity WHERE setype = ? AND label = ? AND deleted = 0',
        array($moduleName, $title)
    );

    $numRows = $adb->num_rows($result);
    if ($numRows == 0) {
        error_log("[deleteRecordByModuleAndTitle] no record found module={$moduleName} title={$title}");
        return;
    }

    for ($i = 0; $i < $numRows; $i++) {
        $recordId = $adb->query_result($result, $i, 'crmid');
        try {
            $recordModel = Vtiger_Record_Model::getInstanceById($recordId, $moduleName);
            $recordModel->delete(); // soft delete -> vtiger_crmentity.deleted = 1 (recycle bin)
            error_log("[deleteRecordByModuleAndTitle] soft-deleted module={$moduleName} id={$recordId} title={$title}");
        } catch (Exception $e) {
            error_log("[deleteRecordByModuleAndTitle] error deleting id={$recordId}: " . $e->getMessage());
        }
    }
}

function VTEntityMethodTask_deleteRecordByModuleAndTitle_fields() {
    return array(
        array('name' => 'module', 'label' => 'Module Name'),
        array('name' => 'title',  'label' => 'Record Title'),
    );
}
