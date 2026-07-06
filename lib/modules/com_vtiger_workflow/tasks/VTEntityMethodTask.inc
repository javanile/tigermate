<?php
/*+**********************************************************************************
 * The contents of this file are subject to the vtiger CRM Public License Version 1.0
 * ("License"); You may not use this file except in compliance with the License
 * The Original Code is:  vtiger CRM Open Source
 * The Initial Developer of the Original Code is vtiger.
 * Portions created by vtiger are Copyright (C) vtiger.
 * All Rights Reserved.
 ************************************************************************************/
require_once('modules/com_vtiger_workflow/VTEntityMethodManager.inc');
require_once('modules/com_vtiger_workflow/VTSimpleTemplate.inc');
require_once('modules/com_vtiger_workflow/VTEntityCache.inc');
require_once('modules/com_vtiger_workflow/VTWorkflowUtils.php');
class VTEntityMethodTask extends VTTask{

	public $executeImmediately = true;

	public function getFieldNames(){return array('methodName', 'parameters');}
	public function doTask($entityData){
		global $adb;
		$emm = new VTEntityMethodManager($adb);
		// $this->parameters may arrive either as a raw JSON string or as an already
		// decoded array depending on how the task was loaded; handle both safely.
		$params = $this->parameters;
		if (is_string($params)) {
			$params = ($params !== '') ? json_decode($params, true) : array();
		}
		if (!is_array($params)) {
			$params = array();
		}

		// Resolve workflow merge-tags (e.g. $projectname) contained in the task
		// parameters against the triggering record, so custom methods receive the
		// actual field values instead of the raw placeholders.
		if (is_array($params) && !empty($params)) {
			$util = new VTWorkflowUtils();
			$admin = $util->adminUser();
			$entityCache = new VTEntityCache($admin);
			$entityId = $entityData->getId();
			foreach ($params as $key => $value) {
				if (is_string($value) && strpos($value, '$') !== false) {
					$template = new VTSimpleTemplate($value);
					$params[$key] = $template->render($entityCache, $entityId);
				}
			}
		}

		$emm->executeMethod($entityData, $this->methodName, $params);
	}
}
?>