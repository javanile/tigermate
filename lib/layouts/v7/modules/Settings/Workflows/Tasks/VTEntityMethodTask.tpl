{*<!--
/*********************************************************************************
** The contents of this file are subject to the vtiger CRM Public License Version 1.0
* ("License"); You may not use this file except in compliance with the License
* The Original Code is: vtiger CRM Open Source
* The Initial Developer of the Original Code is vtiger.
* Portions created by vtiger are Copyright (C) vtiger.
* All Rights Reserved.
*
********************************************************************************/
-->*}
{strip}
	<input type="hidden" name="parameters" id="entityMethodParameters" value="{$TASK_OBJECT->parameters|escape:'html'}">

	<div class="row form-group">
        <div class="col-sm-6 col-xs-6">
            <div class="row">
                <div class="col-sm-3 col-xs-3">{vtranslate('LBL_METHOD_NAME',$QUALIFIED_MODULE)} :</div>
                <div class="col-sm-8 col-xs-8">
                    {assign var=ENTITY_METHODS value=$WORKFLOW_MODEL->getEntityMethods()}
                    {if empty($ENTITY_METHODS)}
                        <div class="alert alert-info">{vtranslate('LBL_NO_METHOD_IS_AVAILABLE_FOR_THIS_MODULE',$QUALIFIED_MODULE)}</div>
                    {else}
                        <select name="methodName" id="entityMethodName" class="select2">
                            {foreach from=$ENTITY_METHODS item=METHOD}
                                <option {if $TASK_OBJECT->methodName eq $METHOD}selected="" {/if} value="{$METHOD}">{vtranslate($METHOD,$QUALIFIED_MODULE)}</option>
                            {/foreach}
                        </select>
                    {/if}
                </div>
            </div>
        </div>
	</div>

	<div id="entityMethodDynamicFields"></div>

	{* Hidden source of the module field list ("$columnname" merge-tags), reused by
	   each dynamic parameter when the user picks the "Campo" value type. Additive:
	   does not affect existing behaviour when a parameter is left as raw value. *}
	<div id="entityMethodFieldOptions" style="display:none;"><select>{$ALL_FIELD_OPTIONS}</select></div>
	<input type="hidden" id="entityMethodModuleNameFallback" value="{$WORKFLOW_MODEL->get('module_name')|escape:'html'}">

	<script type="text/javascript">
	{literal}
	(function(){
		var moduleNameVal = jQuery('#module_name').val() || jQuery('#entityMethodModuleNameFallback').val() || '';
		var savedParams   = {};
		try { savedParams = JSON.parse(jQuery('#entityMethodParameters').val() || '{}'); } catch(e){}

		function renderFields(fields) {
			var container = jQuery('#entityMethodDynamicFields');
			container.empty();
			if (!fields || fields.length === 0) return;

			var fieldOptionsHtml = jQuery('#entityMethodFieldOptions select').html() || '';

			jQuery.each(fields, function(i, field) {
				var val = savedParams[field.name] !== undefined ? savedParams[field.name] : '';
				var row = jQuery(
					'<div class="row form-group entityMethodParamRow" data-param="' + field.name + '">' +
						'<div class="col-sm-8 col-xs-8">' +
							'<div class="row">' +
								'<div class="col-sm-3 col-xs-3">' + field.label + ' :</div>' +
								'<div class="col-sm-3 col-xs-3">' +
									'<select class="inputElement entityMethodParamType">' +
										'<option value="raw">Valore</option>' +
										'<option value="field">Campo</option>' +
									'</select>' +
								'</div>' +
								'<div class="col-sm-6 col-xs-6">' +
									'<input type="text" class="inputElement entityMethodParamValue" data-mode="raw" value="">' +
									'<select class="inputElement entityMethodParamValue entityMethodFieldSelect" data-mode="field" style="display:none;"></select>' +
								'</div>' +
							'</div>' +
						'</div>' +
					'</div>'
				);

				// Populate the field dropdown ("$columnname" options come from ALL_FIELD_OPTIONS).
				var fieldSelect = row.find('.entityMethodFieldSelect');
				fieldSelect.html('<option value=""></option>' + fieldOptionsHtml);

				// Default the value type: "Campo" only when the saved value matches a known
				// field option, otherwise "Valore" (keeps old raw values working unchanged).
				var isFieldValue = false;
				if (val !== '') {
					fieldSelect.find('option').each(function(){
						if (this.value === val) { isFieldValue = true; return false; }
					});
				}

				if (isFieldValue) {
					row.find('.entityMethodParamType').val('field');
					fieldSelect.val(val).show();
					row.find('input.entityMethodParamValue').hide();
				} else {
					row.find('.entityMethodParamType').val('raw');
					row.find('input.entityMethodParamValue').val(val).show();
					fieldSelect.hide();
				}

				container.append(row);
			});

			container.on('input change', '.entityMethodParamValue', serializeParams);
			container.on('change', '.entityMethodParamType', function(){
				var scope = jQuery(this).closest('.entityMethodParamRow');
				if (jQuery(this).val() === 'field') {
					scope.find('input.entityMethodParamValue').hide();
					scope.find('select.entityMethodParamValue').show();
				} else {
					scope.find('select.entityMethodParamValue').hide();
					scope.find('input.entityMethodParamValue').show();
				}
				serializeParams();
			});
		}

		function serializeParams() {
			var params = {};
			jQuery('.entityMethodParamRow').each(function(){
				var row = jQuery(this);
				var param = row.data('param');
				var mode = row.find('.entityMethodParamType').val();
				if (mode === 'field') {
					params[param] = row.find('select.entityMethodParamValue').val() || '';
				} else {
					params[param] = row.find('input.entityMethodParamValue').val() || '';
				}
			});
			jQuery('#entityMethodParameters').val(JSON.stringify(params));
		}

		function loadFields(methodName) {
			if (!methodName) { jQuery('#entityMethodDynamicFields').empty(); return; }
			jQuery.post('index.php', {
				module:      'Workflows',
				parent:      'Settings',
				action:      'EntityMethodFields',
				mode:        'get',
				methodName:  methodName,
				module_name: moduleNameVal
			}, function(response) {
				var fields = (response && response.result) ? response.result : [];
				renderFields(fields);
			}, 'json');
		}

		var initialMethod = jQuery('#entityMethodName').val();
		if (initialMethod) loadFields(initialMethod);

		jQuery(document).on('change', '#entityMethodName', function(){
			savedParams = {};
			jQuery('#entityMethodParameters').val('');
			loadFields(jQuery(this).val());
		});

		jQuery('#saveTask').on('submit', serializeParams);
	})();
	{/literal}
	</script>
{/strip}
