/**
 * @NApiVersion 2.1
 * @NScriptType Suitelet
 */

define([
    'N/ui/serverWidget',
    'N/query',
    'N/log'
], (serverWidget, query, log) => {

    const PAGE_SIZE = 1000;

    function onRequest(context) {

        try {

            const params = context.request.parameters;

            const subsidiary = params.custpage_subsidiary || '';
            const recordType = params.custpage_recordtype || '';
            const approver = params.custpage_approver || '';

            log.audit({
                title: 'Approval Matrix - Selected Filters',
                details: {
                    subsidiary: subsidiary || 'ALL',
                    recordType: recordType || 'ALL',
                    approver: approver || 'ALL'
                }
            });

            const form = serverWidget.createForm({
                title: 'Approval Matrix Results'
            });

            // FILTER FIELDS

            const subsidiaryField = form.addField({
                id: 'custpage_subsidiary',
                type: serverWidget.FieldType.SELECT,
                label: 'Subsidiary'
            });

            const recordTypeField = form.addField({
                id: 'custpage_recordtype',
                type: serverWidget.FieldType.SELECT,
                label: 'Record Type'
            });

            const approverField = form.addField({
                id: 'custpage_approver',
                type: serverWidget.FieldType.SELECT,
                label: 'Approver'
            });

            populateSubsidiaries(subsidiaryField);
            populateRecordTypes(recordTypeField);
            populateApprovers(approverField);

            subsidiaryField.defaultValue = subsidiary;
            recordTypeField.defaultValue = recordType;
            approverField.defaultValue = approver;

            form.addSubmitButton({
                label: 'Apply Filters'
            });

            // ORIGINAL SQL QUERY

            let sql = `
                SELECT
                    ar.custrecord_sas_ar_subsidiary AS subsidiary,
                    s.name AS subsidiary_name,
                    ar.id AS approval_rule_internal_id,
                    ar.name AS approval_rule,

                    BUILTIN.DF(
                        ar.custrecord_sas_ar_record_name
                    ) AS record_name,

                    ar.custrecord_sas_ar_priority AS priority,

                    ar.custrecord_sas_ar_generallimit
                        AS record_amount_limit,

                    BUILTIN.DF(
                        am.custrecord_sas_am_approvertype
                    ) AS approver_type,

                    CASE
                        WHEN e.entityid LIKE 'EM%'
                        THEN e.entityid || ' ' ||
                             e.firstname || ' ' || e.lastname
                        ELSE e.entityid
                    END AS approver,

                    am.custrecord_sas_am_minapprovalamount
                        AS min_approval_amount,

                    am.custrecord_sas_am_maxapprovalamount
                        AS max_approval_amount,

                    ss.name AS saved_search_name,
                    ss.id AS saved_search_internal_id

                FROM CUSTOMRECORD_SAS_APPROVALMATRIX am

                JOIN CUSTOMRECORD_SAS_APPROVALRULE ar
                    ON ar.id = am.custrecord_sas_am_approvalrule

                JOIN SUBSIDIARY s
                    ON s.id = ar.custrecord_sas_ar_subsidiary

                JOIN SavedSearch ss
                    ON ss.id = ar.custrecord_sas_ar_savedsearchfilter

                LEFT JOIN employee e
                    ON e.id = am.custrecord_sas_am_approver

                WHERE am.isinactive = 'F'
                AND ar.isinactive = 'F'
            `;

            const sqlParams = [];

            // SUBSIDIARY FILTER

            if (subsidiary) {

                sql += `
                    AND ar.custrecord_sas_ar_subsidiary = ?
                `;

                sqlParams.push(Number(subsidiary));
            }

            // RECORD TYPE FILTER

            if (recordType) {

                sql += `
                    AND ar.custrecord_sas_ar_record_name = ?
                `;

                sqlParams.push(Number(recordType));
            }

            // APPROVER FILTER

            if (approver) {

                sql += `
                    AND am.custrecord_sas_am_approver = ?
                `;

                sqlParams.push(Number(approver));
            }

            sql += `
                ORDER BY
                    ar.custrecord_sas_ar_priority ASC,
                    ar.id,
                    am.id
            `;

            // LOG SQL FILTER PARAMETERS

            log.audit({
                title: 'Approval Matrix - SQL Parameters',
                details: {
                    parameters: sqlParams,
                    queryLength: sql.length
                }
            });

            // EXECUTE QUERY

            const pagedData = query.runSuiteQLPaged({
                query: sql,
                params: sqlParams,
                pageSize: PAGE_SIZE
            });

            log.audit({
                title: 'Approval Matrix - Query Results',
                details: {
                    totalResults: pagedData.count,
                    totalPages: pagedData.pageRanges.length,
                    pageSize: PAGE_SIZE
                }
            });

            // PAGINATION

            const totalPages = pagedData.pageRanges.length;

            const currentPage = Math.min(
                Math.max(
                    parseInt(params.custpage_page || '0', 10) || 0,
                    0
                ),
                Math.max(totalPages - 1, 0)
            );

            const pageField = form.addField({
                id: 'custpage_page',
                type: serverWidget.FieldType.SELECT,
                label: 'Page'
            });

            const pagesToDisplay = Math.max(totalPages, 1);

            for (let i = 0; i < pagesToDisplay; i++) {

                pageField.addSelectOption({
                    value: String(i),
                    text: 'Page ' + (i + 1)
                });

            }

            pageField.defaultValue = String(currentPage);

            // RESULTS SUBLIST

            const sublist = form.addSublist({
                id: 'custpage_results',
                type: serverWidget.SublistType.LIST,
                label: 'Approval Matrix Results'
            });

            const columns = [
                ['subsidiary_name', 'Subsidiary'],
                ['approval_rule_internal_id', 'Rule Internal ID'],
                ['approval_rule', 'Approval Rule'],
                ['record_name', 'Record Type'],
                ['priority', 'Priority'],
                ['record_amount_limit', 'Record Amount Limit'],
                ['approver_type', 'Approver Type'],
                ['approver', 'Approver'],
                ['min_approval_amount', 'Minimum Approval'],
                ['max_approval_amount', 'Maximum Approval'],
                ['saved_search_name', 'Saved Search'],
                ['saved_search_internal_id', 'Saved Search ID']
            ];

            columns.forEach(column => {

                sublist.addField({
                    id: 'custpage_' + column[0],
                    type: serverWidget.FieldType.TEXT,
                    label: column[1]
                });

            });

            // LOAD CURRENT PAGE

            let results = [];

            if (totalPages > 0) {

                const page = pagedData.fetch({
                    index: currentPage
                });

                results = page.data.asMappedResults();

            }

            // TRACK SUBSIDIARIES IN RESULTS

            const subsidiarySummary = {};

            results.forEach(result => {

                const subsidiaryName =
                    result.subsidiary_name || 'UNKNOWN';

                subsidiarySummary[subsidiaryName] =
                    (subsidiarySummary[subsidiaryName] || 0) + 1;

            });

            log.audit({
                title: 'Approval Matrix - Current Page Subsidiaries',
                details: {
                    currentPage: currentPage + 1,
                    recordsOnPage: results.length,
                    subsidiaryBreakdown: subsidiarySummary
                }
            });

            // POPULATE SUBLIST

            results.forEach((result, index) => {

                columns.forEach(column => {

                    const value = result[column[0]];

                    if (
                        value !== null &&
                        value !== undefined &&
                        value !== ''
                    ) {

                        sublist.setSublistValue({
                            id: 'custpage_' + column[0],
                            line: index,
                            value: String(value)
                        });

                    }

                });

            });

            // SUMMARY

            const summary = form.addField({
                id: 'custpage_summary',
                type: serverWidget.FieldType.INLINEHTML,
                label: ' '
            });

            summary.defaultValue =
                '<div style="padding:12px;font-size:14px;">' +
                '<b>Total Results:</b> ' + pagedData.count +
                ' &nbsp; | &nbsp; ' +
                '<b>Records on Current Page:</b> ' + results.length +
                ' &nbsp; | &nbsp; ' +
                '<b>Page:</b> ' + (currentPage + 1) +
                ' of ' + pagesToDisplay +
                '</div>';

            context.response.writePage(form);

        } catch (e) {

            log.error({
                title: 'Approval Matrix - Suitelet Error',
                details: {
                    name: e.name,
                    message: e.message,
                    stack: e.stack
                }
            });

            context.response.write(
                'Error loading Approval Matrix Results: ' +
                e.message
            );

        }

    }

    // SUBSIDIARY DROPDOWN

    function populateSubsidiaries(field) {

        field.addSelectOption({
            value: '',
            text: 'All Subsidiaries'
        });

        const sql = `
            SELECT id, name
            FROM subsidiary
            WHERE isinactive = 'F'
            ORDER BY name
        `;

        const results = query.runSuiteQL({
            query: sql,
            metaDataProvider: 'STATIC'
        }).asMappedResults();

        log.audit({
            title: 'Approval Matrix - Subsidiary Dropdown',
            details: {
                subsidiaryCount: results.length
            }
        });

        results.forEach(row => {

            field.addSelectOption({
                value: String(row.id),
                text: String(row.name)
            });

        });

    }

    // RECORD TYPE DROPDOWN

    function populateRecordTypes(field) {

        field.addSelectOption({
            value: '',
            text: 'All Record Types'
        });

        const sql = `
            SELECT DISTINCT
                ar.custrecord_sas_ar_record_name AS id,
                BUILTIN.DF(
                    ar.custrecord_sas_ar_record_name
                ) AS name
            FROM CUSTOMRECORD_SAS_APPROVALRULE ar
            WHERE ar.isinactive = 'F'
            AND ar.custrecord_sas_ar_record_name IS NOT NULL
            ORDER BY name
        `;

        const results = query.runSuiteQL({
            query: sql,
            metaDataProvider: 'STATIC'
        }).asMappedResults();

        results.forEach(row => {

            field.addSelectOption({
                value: String(row.id),
                text: String(row.name)
            });

        });

    }

    // APPROVER DROPDOWN

    function populateApprovers(field) {

        field.addSelectOption({
            value: '',
            text: 'All Approvers'
        });

        const sql = `
            SELECT DISTINCT
                e.id,
                CASE
                    WHEN e.entityid LIKE 'EM%'
                    THEN e.entityid || ' ' ||
                         e.firstname || ' ' || e.lastname
                    ELSE e.entityid
                END AS approver
            FROM CUSTOMRECORD_SAS_APPROVALMATRIX am
            JOIN CUSTOMRECORD_SAS_APPROVALRULE ar
                ON ar.id = am.custrecord_sas_am_approvalrule
            JOIN employee e
                ON e.id = am.custrecord_sas_am_approver
            WHERE am.isinactive = 'F'
            AND ar.isinactive = 'F'
            ORDER BY approver
        `;

        const results = query.runSuiteQL({
            query: sql,
            metaDataProvider: 'STATIC'
        }).asMappedResults();

        results.forEach(row => {

            field.addSelectOption({
                value: String(row.id),
                text: String(row.approver)
            });

        });

    }

    return {
        onRequest: onRequest
    };

});
