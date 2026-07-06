{*<!--
/*********************************************************************************
** The contents of this file are subject to the vtiger CRM Public License Version 1.0
* ("License"); You may not use this file except in compliance with the License
* The Original Code is:  vtiger CRM Open Source
* The Initial Developer of the Original Code is vtiger.
* Portions created by vtiger are Copyright (C) vtiger.
* All Rights Reserved.
*
********************************************************************************/
-->*}
{strip}
<style>
    {foreach from=$TASK_STATUS_COLOR item=COLOR key=STATUS}
        {Project_Record_Model::getGanttStatusCss($STATUS, $COLOR)}
        {Project_Record_Model::getGanttSvgStatusCss($STATUS, $COLOR)}
    {/foreach}
    .taskStatusSVG[status="STATUS_MILESTONE"] { fill: #e67e22; }
    .taskStatus[status="STATUS_MILESTONE"]    { background-color: #e67e22; }
    .taskBoxSVG[data-type="milestone"] .taskLayout { fill: url(#taskGrad); opacity: 0.85; }
    .taskBoxSVG[data-type="milestone"] .taskLayout { stroke: #e67e22; stroke-width: 2px; }
    {if $CRM_FLAVOR == 'construction'}
    #workSpace .gdfColHeader:nth-child(2),
    #workSpace .taskEditRow td.gdfCell.noClip,
    .reportActions {
        display: none !important;
    }
    {/if}
</style>
{if !empty($PROJECT_TASKS['tasks'])}
    <div class="pull-right" style="margin-right: 5px;">
        <span id="ganttOwnerFilterContainer" style="margin: 2px; display: inline-block;">
            <select id="ganttOwnerFilter" class="form-control input-sm" style="width: 220px;" disabled="disabled">
                <option value="">Assegnato a: tutti</option>
            </select>
        </span>
        <span style="margin: 2px;">
            <button class="btn textual zoomOut" title="zoom out">
                <span class="teamworkIcon">)</span>
            </button>
        </span>
        <span style="margin: 2px;">
            <button class="btn textual zoomIn" title="zoom in">
                <span class="teamworkIcon">(</span>
            </button>
        </span>
        <span style="margin: 2px;">
            <a href="index.php?module=Project&view=ExportChart&record={$PARENT_ID}" target="_blank" class="btn reportActions btn-default">
                {vtranslate('LBL_REPORT_PRINT', 'Reports')}
            </a>
        </span>
        <span style="margin: 2px;">
            <button class="btn btn-default" id="toggleGanttLegend" title="{vtranslate('LBL_INFO',$MODULE)}">
                <i class="fa fa-info-circle"></i>
            </button>
        </span>
    </div>
    <br />
    <br />
    <input id="projecttasks"  type="hidden" value="{Vtiger_Util_Helper::toSafeHTML(Zend_Json::encode($PROJECT_TASKS))}">
    <input id="originalprojecttasks" type="hidden" value="{Vtiger_Util_Helper::toSafeHTML(Zend_Json::encode($PROJECT_TASKS))}">
    <input id="userDateFormat" type="hidden" value="{$USER_DATE_FORMAT}">
    <div id="workSpace" style="clear:both;padding:0px;border:1px solid #e5e5e5;position:relative;margin:0 5px;overflow:auto;"></div>
    <div id="gantEditorTemplates" style="display:none;">
        <div class="__template__" type="TASKSEDITHEAD"><!--
        <table class="gdfTable" cellspacing="0" cellpadding="0">
          <thead>
          <tr style='height:50px'>
            <th class="gdfColHeader" style="width:35px;"></th>
            <th class="gdfColHeader" style="width:50px;" >{vtranslate('LBL_STATUS', $MODULE)}</th>
            <th class="gdfColHeader cursorPointer" style="width:160px;" data-name="name" data-text="{vtranslate('LBL_TASK_NAME', $MODULE)}">{vtranslate('LBL_TASK_NAME', $MODULE)}</th>
            <th class="gdfColHeader cursorPointer" style="width:80px;" data-name="startdate" data-text="{vtranslate('LBL_START_DATE', $MODULE)}" >{vtranslate('LBL_START_DATE', $MODULE)}</th>
            <th class="gdfColHeader cursorPointer" style="width:80px;" data-name="enddate" data-text="{vtranslate('LBL_END_DATE', $MODULE)}" >{vtranslate('LBL_END_DATE', $MODULE)}</th>
            <th class="gdfColHeader cursorPointer" style="width:80px;" data-name="duration" data-text="{vtranslate('LBL_DURATION', $MODULE)}">{vtranslate('LBL_DURATION', $MODULE)}</th>
          </tr>
          </thead>
        </table>
        --></div>

        <div class="__template__" type="TASKROW"><!--
        <tr taskId="(#=obj.id#)" class="taskEditRow" level="(#=level#)">
          <th class="gdfCell editTask" align="right" style="cursor:pointer;" data-recordid="(#=obj.recordid#)"><span class="taskRowIndex">(#=obj.getRow()+1#)</span> <span class="teamworkIcon" style="font-size:12px;" >e</span></th>
          <td class="gdfCell noClip" align="center"><div class="taskStatus cvcColorSquare" status="(#=obj.status#)"></div></td>
          <td class="gdfCell indentCell" style="padding-left:(#=obj.level*10#)px;">
            <div class="(#=obj.isParent()?'exp-controller expcoll exp':'exp-controller'#)" align="center"></div>
            (#=obj.name#)
          </td>

          <td class="gdfCell" name="start"></td>
          <td class="gdfCell" name="end"></td>
          <td class="gdfCell" name="durationtext">(#=obj.duration#)</td>
        </tr>
        --></div>

        <div class="__template__" type="TASKEMPTYROW"><!--
        <tr class="taskEditRow emptyRow" >
          <th class="gdfCell" align="right"></th>
          <td class="gdfCell noClip" align="center"></td>
          <td class="gdfCell"></td>
          <td class="gdfCell"></td>
          <td class="gdfCell"></td>
          <td class="gdfCell"></td>
        </tr>
        --></div>

        <div class="__template__" type="TASKBAR"><!--
        <div class="taskBox taskBoxDiv (#=obj.ganttUsesCustomProgress?'hasCustomProgress':''#)" taskId="(#=obj.id#)" >
          <div class="layout (#=obj.hasExternalDep?'extDep':''#)">
            <div class="taskStatus" status="(#=obj.status#)"></div>
            <div class="taskProgress" style="width:(#=obj.progress>100?100:obj.progress#)%; background-color:(#=obj.progress>100?'red':'rgb(153,255,51);'#);"></div>
            <div class="ganttCustomProgressBars (#=obj.ganttUsesCustomProgress?'active':''#) (#=(obj.ganttHasPrimaryProgressSlot && obj.ganttHasSecondaryProgressSlot)?'double':'single'#)">
                <div class="ganttCustomProgressBar" style="width:(#=obj.ganttHasPrimaryProgressSlot ? obj.ganttPrimaryProgress : obj.ganttSecondaryProgress#)%;"></div>
                (# if (obj.ganttHasPrimaryProgressSlot && obj.ganttHasSecondaryProgressSlot) { #)
                    <div class="ganttCustomProgressBar" style="width:(#=obj.ganttSecondaryProgress#)%;"></div>
                (# } #)
            </div>
            <div class="milestone (#=obj.startIsMilestone?'active':''#)" ></div>

            <div class="taskLabel"></div>
            <div class="milestone end (#=obj.endIsMilestone?'active':''#)" ></div>
          </div>
        </div>
        --></div>

        <div class="__template__" type="CHANGE_STATUS"><!--
          <div class="taskStatusBox">
            <div class="taskStatus cvcColorSquare" status="STATUS_ACTIVE" title="active"></div>
            <div class="taskStatus cvcColorSquare" status="STATUS_DONE" title="completed"></div>
            <div class="taskStatus cvcColorSquare" status="STATUS_FAILED" title="failed"></div>
            <div class="taskStatus cvcColorSquare" status="STATUS_SUSPENDED" title="suspended"></div>
            <div class="taskStatus cvcColorSquare" status="STATUS_UNDEFINED" title="undefined"></div>
          </div>
        --></div>


        <div class="__template__" type="TASK_EDITOR"><!--
        <div class="ganttTaskEditor">
        <table width="100%">
          <tr>
            <td>
              <table cellpadding="5">
                <tr>
                  <td><label for="code">code/short name</label><br><input type="text" name="code" id="code" value="" class="formElements"></td>
                 </tr><tr>
                  <td><label for="name">name</label><br><input type="text" name="name" id="name" value=""  size="35" class="formElements"></td>
                </tr>
                <tr></tr>
                  <td>
                    <label for="description">description</label><br>
                    <textarea rows="5" cols="30" id="description" name="description" class="formElements"></textarea>
                  </td>
                </tr>
              </table>
            </td>
            <td valign="top">
              <table cellpadding="5">
                <tr>
                <td colspan="2"><label for="status">status</label><br><div id="status" class="taskStatus" status=""></div></td>
                <tr>
                <td colspan="2"><label for="progress">progress</label><br><input type="text" name="progress" id="progress" value="" size="3" class="formElements"></td>
                </tr>
                <tr>
                <td><label for="start">start</label><br><input type="text" name="start" id="start"  value="" class="date" size="10" class="formElements"><input type="checkbox" id="startIsMilestone"> </td>
                <td rowspan="2" class="graph" style="padding-left:50px"><label for="duration">dur.</label><br><input type="text" name="duration" id="duration" value=""  size="5" class="formElements"></td>
              </tr><tr>
                <td><label for="end">end</label><br><input type="text" name="end" id="end" value="" class="date"  size="10" class="formElements"><input type="checkbox" id="endIsMilestone"></td>
              </table>
            </td>
          </tr>
          </table>

        <h2>assignments</h2>
        <table  cellspacing="1" cellpadding="0" width="100%" id="assigsTable">
          <tr>
            <th style="width:100px;">name</th>
            <th style="width:70px;">role</th>
            <th style="width:30px;">est.wklg.</th>
            <th style="width:30px;" id="addAssig"><span class="teamworkIcon" style="cursor: pointer">+</span></th>
          </tr>
        </table>

        <div style="text-align: right; padding-top: 20px"><button id="saveButton" class="button big">save</button></div>
        </div>
        --></div>


        <div class="__template__" type="ASSIGNMENT_ROW"><!--
        <tr taskId="(#=obj.task.id#)" assigId="(#=obj.assig.id#)" class="assigEditRow" >
          <td ><select name="resourceId"  class="formElements" (#=obj.assig.id.indexOf("tmp_")==0?"":"disabled"#) ></select></td>
          <td ><select type="select" name="roleId"  class="formElements"></select></td>
          <td ><input type="text" name="effort" value="(#=getMillisInHoursMinutes(obj.assig.effort)#)" size="5" class="formElements"></td>
          <td align="center"><span class="teamworkIcon delAssig" style="cursor: pointer">d</span></td>
        </tr>
        --></div>


        <div class="__template__" type="RESOURCE_EDITOR"><!--
        <div class="resourceEditor" style="padding: 5px;">

          <h2>Project team</h2>
          <table  cellspacing="1" cellpadding="0" width="100%" id="resourcesTable">
            <tr>
              <th style="width:100px;">name</th>
              <th style="width:30px;" id="addResource"><span class="teamworkIcon" style="cursor: pointer">+</span></th>
            </tr>
          </table>

          <div style="text-align: right; padding-top: 20px"><button id="resSaveButton" class="button big">save</button></div>
        </div>
        --></div>


        <div class="__template__" type="RESOURCE_ROW"><!--
        <tr resId="(#=obj.id#)" class="resRow" >
          <td ><input type="text" name="name" value="(#=obj.name#)" style="width:100%;" class="formElements"></td>
          <td align="center"><span class="teamworkIcon delRes" style="cursor: pointer">d</span></td>
        </tr>
        --></div>
    </div>
    {if $CRM_FLAVOR == 'construction'}
    <div id="ganttLegendPanel" style="display:none; margin-top: 10px;">
        <div style="display:flex; flex-wrap:wrap; align-items:center; gap:16px; padding:5px 10px; border:1px solid #e5e5e5; background:#fafafa;">
            {if !empty($GANTT_PRIMARY_FIELD_LABEL)}
            <div style="display:flex; align-items:center; gap:6px;">
                <div style="width:28px; height:12px; background:rgba(255,255,255,0.75); border:1px solid #aaa; border-radius:2px;"></div>
                <span style="white-space:nowrap;">{$GANTT_PRIMARY_FIELD_LABEL}</span>
            </div>
            {/if}
            {if !empty($GANTT_SECONDARY_FIELD_LABEL)}
            <div style="display:flex; align-items:center; gap:6px;">
                <div style="width:28px; height:12px; background:rgba(54,73,82,0.82); border-radius:2px;"></div>
                <span style="white-space:nowrap;">{$GANTT_SECONDARY_FIELD_LABEL}</span>
            </div>
            {/if}
        </div>
    </div>
    {else}
    <div id="ganttLegendPanel" style="display:none; margin-top: 10px;">
        <div class="row" style="padding: 5px;">
            <div class="col-lg-4">
                <table class="table table-condensed table-striped table-bordered ">
                    <thead>
                        <tr>
                            <td></td>
                            <td><b>{vtranslate('LBL_STATUS', $MODULE)}</b></td>
                        </tr>
                    </thead>
                    <tbody>
                        {foreach from=$TASK_STATUS item=STATUS_NAME}
                            {assign var=STATUS_NAME value=trim($STATUS_NAME)}
                            <tr>
                                <td>
                                    <div class="row">
                                        <div class="col-lg-3"> &nbsp; </div>
                                        <div class="col-lg-3">
                                            <div status="{Project_Record_Model::getGanttStatus($STATUS_NAME)}" class="taskStatus cvcColorSquare"></div>
                                        </div>
                                        {if $STATUS_FIELD_MODEL->isEditable()}
                                            <div class="col-lg-3">
                                                <a onclick="javascript:Project_Detail_Js.showEditColorModel('index.php?module={$MODULE}&view=EditAjax&mode=editColor&status={$STATUS_NAME}', this)" data-status="{$STATUS_NAME}" data-color="{$TASK_STATUS_COLOR[$STATUS_NAME]}"><i title="{vtranslate('LBL_EDIT_COLOR', $MODULE)}" class="fa fa-pencil alignMiddle"></i></a>&nbsp;
                                            </div>
                                        {/if}
                                    </div>
                                </td>
                                <td>{vtranslate($STATUS_NAME,'ProjectTask')}</td>
                            </tr>
                        {/foreach}
                    </tbody>
                </table>
            </div>
            <div class="col-lg-8">
                <div style="position: relative;width:93%" class="row alert-info well">
                    <span class="span alert-info">
                        <span style="padding: 1%"><b>{vtranslate('LBL_INFO',$MODULE)}</b></span>
                        <ul>
                            <li>{vtranslate('LBL_GANTT_INFO1', $MODULE)}</li>
                            <li>{vtranslate('LBL_GANTT_INFO2', $MODULE)}</li>
                        </ul>
                    </span>
                </div>
            </div>
        </div>
    </div>
    {/if}
    <script type="text/javascript">
        var ganttParentId = '{$PARENT_ID}';
        var ganttModuleName = '{$MODULE}';
        {literal}
        jQuery(document).ready(function($) {
            var ganttOwnerFilterInitialized = false;

            function resizeGanttWorkspace() {
                var $ws = $('#workSpace');
                if ($ws.length === 0) return;
                var windowHeight = window.innerHeight || $(window).height();
                var legendHeight = $('#ganttLegendPanel').is(':visible') ? $('#ganttLegendPanel').outerHeight(true) : 0;
                // small bottom gap so the page never grows a vertical scrollbar
                var bottomGap = 12;

                // Pass 1: first estimate from viewport-relative top of the workspace
                var rectTop = $ws[0].getBoundingClientRect().top;
                var newHeight = windowHeight - rectTop - legendHeight - bottomGap;
                if (newHeight < 200) newHeight = 200;
                // border-box so the 1px border is included in the computed height
                $ws.css({ 'box-sizing': 'border-box', 'height': newHeight + 'px' });

                // Pass 2: whatever still overflows the page (footer, top bar
                // compensation, outer margins, ...) is subtracted so that no
                // page-level vertical scrollbar appears. The Gantt keeps its
                // own internal scroll inside #workSpace.
                var overflow = document.documentElement.scrollHeight - windowHeight;
                if (overflow > 0) {
                    newHeight -= overflow;
                    if (newHeight < 200) newHeight = 200;
                    $ws.css('height', newHeight + 'px');
                }
            }
            resizeGanttWorkspace();
            $(window).on('resize', resizeGanttWorkspace);
            $(window).on('load', resizeGanttWorkspace);
            setTimeout(resizeGanttWorkspace, 350);
            $('#toggleGanttLegend').on('click', function() {
                $(this).toggleClass('active');
                $('#ganttLegendPanel').slideToggle(resizeGanttWorkspace);
            });

            function getOriginalGanttData() {
                var source = $('#originalprojecttasks').val() || $('#projecttasks').val();
                if (!source) {
                    return null;
                }
                try {
                    return JSON.parse(source);
                } catch (e) {
                    return null;
                }
            }

            function cloneGanttData(data) {
                return JSON.parse(JSON.stringify(data));
            }

            function normalizeOwnerLabel(label) {
                label = $.trim(label || '');
                label = label.replace(/\s+/g, ' ');
                if (!label || /^----/.test(label)) {
                    return 'Non assegnato';
                }
                return label;
            }

            function getTaskModuleName(task) {
                return task.type === 'milestone' ? 'ProjectMilestone' : 'ProjectTask';
            }

            function extractOwnerLabel(html) {
                var nodes = $.parseHTML(html, document, false) || [];
                var $html = $('<div></div>').append(nodes);
                var $selectedOwner = $html.find('select[name="assigned_user_id"] option:selected').first();
                return normalizeOwnerLabel($selectedOwner.text());
            }

            function fetchOwnerLabel(task) {
                var requestData;
                if (task.type === 'milestone') {
                    requestData = {
                        module: 'ProjectMilestone',
                        view: 'Edit',
                        record: task.recordid,
                        app: 'PROJECT'
                    };
                } else {
                    requestData = {
                        module: 'ProjectTask',
                        view: 'QuickEditAjax',
                        record: task.recordid,
                        parentid: ganttParentId,
                        returnview: 'Detail',
                        returnmode: 'showChart',
                        returnmodule: ganttModuleName,
                        returnrecord: ganttParentId
                    };
                }

                return $.ajax({
                    url: 'index.php',
                    type: 'GET',
                    data: requestData,
                    cache: true
                }).then(function(html) {
                    return extractOwnerLabel(html);
                }, function() {
                    return 'Non assegnato';
                });
            }

            function populateOwnerFilter(data) {
                var $filter = $('#ganttOwnerFilter');
                var owners = {};
                $.each(data.tasks || [], function(_, task) {
                    var ownerLabel = normalizeOwnerLabel(task.ownerLabel);
                    owners[ownerLabel] = true;
                });

                var sortedOwners = Object.keys(owners).sort(function(a, b) {
                    a = a.toLowerCase();
                    b = b.toLowerCase();
                    if (a < b) {
                        return -1;
                    }
                    if (a > b) {
                        return 1;
                    }
                    return 0;
                });

                $filter.empty();
                $filter.append('<option value="">Assegnato a: tutti</option>');
                $.each(sortedOwners, function(_, ownerLabel) {
                    var $option = $('<option></option>').val(ownerLabel).text(ownerLabel);
                    $filter.append($option);
                });
                $filter.prop('disabled', false);
            }

            function applyOwnerFilter() {
                var sourceData = window.tmGanttOwnerData || getOriginalGanttData();
                var selectedOwner = $('#ganttOwnerFilter').val();
                if (!sourceData) {
                    return;
                }

                var filteredData = cloneGanttData(sourceData);
                if (selectedOwner) {
                    filteredData.tasks = $.grep(filteredData.tasks || [], function(task) {
                        return normalizeOwnerLabel(task.ownerLabel) === selectedOwner;
                    });
                }

                $('#projecttasks').val(JSON.stringify(filteredData));
                if (window.Project_Detail_Js && Project_Detail_Js.gantt) {
                    Project_Detail_Js.gantt.loadProject(filteredData);
                    Project_Detail_Js.gantt.checkpoint();
                }
                resizeGanttWorkspace();
            }

            function initOwnerFilter() {
                if (ganttOwnerFilterInitialized) {
                    return;
                }

                var originalData = getOriginalGanttData();
                if (!originalData || !originalData.tasks || !originalData.tasks.length) {
                    return;
                }

                ganttOwnerFilterInitialized = true;
                var $filter = $('#ganttOwnerFilter');
                var uniqueTasks = [];
                var seenTasks = {};

                $.each(originalData.tasks, function(_, task) {
                    if (!task.recordid) {
                        return;
                    }
                    var taskKey = getTaskModuleName(task) + ':' + task.recordid;
                    if (seenTasks[taskKey]) {
                        return;
                    }
                    seenTasks[taskKey] = true;
                    uniqueTasks.push(task);
                });

                if (!uniqueTasks.length) {
                    $filter.prop('disabled', true);
                    return;
                }

                $filter.empty().append('<option value="">Caricamento assegnati...</option>');

                var ownerRequests = $.map(uniqueTasks, function(task) {
                    return fetchOwnerLabel(task).then(function(ownerLabel) {
                        task.ownerLabel = ownerLabel;
                    });
                });

                $.when.apply($, ownerRequests).always(function() {
                    var ownerByTask = {};
                    $.each(uniqueTasks, function(_, task) {
                        var taskKey = getTaskModuleName(task) + ':' + task.recordid;
                        ownerByTask[taskKey] = normalizeOwnerLabel(task.ownerLabel);
                    });

                    $.each(originalData.tasks, function(_, task) {
                        var taskKey = getTaskModuleName(task) + ':' + task.recordid;
                        task.ownerLabel = ownerByTask[taskKey] || 'Non assegnato';
                    });

                    window.tmGanttOwnerData = originalData;
                    populateOwnerFilter(originalData);
                    applyOwnerFilter();
                });
            }

            $('#ganttOwnerFilter').on('change', function() {
                applyOwnerFilter();
            });

            setTimeout(initOwnerFilter, 300);
        });
        {/literal}
    </script>
{else} 
    <table class="emptyRecordsDiv">
		<tbody>
			<tr>
				<td>
					{vtranslate('LBL_NO_GANTT_ITEMS_FOUND', 'Settings:Vtiger')}
				</td>
			</tr>
		</tbody>
	</table>
{/if}
{/strip}
