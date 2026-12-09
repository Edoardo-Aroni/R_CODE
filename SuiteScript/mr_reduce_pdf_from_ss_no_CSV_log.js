
/**
 * Business scope:
 * - Delete all existing files in the specified destination folder.
 * - Execute the saved search.
 * - Generate PDF documents for each result.
 * - Save PDFs in the specified File Cabinet folder.
 *
 * Date                 Author                  Comments
 * 09 Dec 2026           Edoardo Aroni          Map Reduce script to generate PDFs from saved search results and save them in a specified folder.
 *
 * @NApiVersion 2.1
 * @NScriptType MapReduceScript
 */
define([
    'N/render',
    'N/file',
    'N/search',
    'N/runtime',
    'N/log'
], (
    render,
    file,
    search,
    runtime,
    log
) => {

    /**
     * 1. DELETE ALL EXISTING FILES FROM DESTINATION FOLDER
     */
    const clearDestinationFolder = folderId => {

        log.audit(
            'Folder Cleanup Started',
            `Cleaning destination folder ID: ${folderId}`
        );

        const fileSearch = search.create({
            type: 'file',
            filters: [
                ['folder', 'anyof', folderId]
            ],
            columns: [
                search.createColumn({
                    name: 'internalid'
                }),
                search.createColumn({
                    name: 'name'
                })
            ]
        });

        const filesToDelete = [];

        const pagedData = fileSearch.runPaged({
            pageSize: 1000
        });

        // Collect file IDs before deletion
        pagedData.pageRanges.forEach(pageRange => {

            const page = pagedData.fetch({
                index: pageRange.index
            });

            page.data.forEach(result => {

                filesToDelete.push({
                    id: result.getValue({
                        name: 'internalid'
                    }),
                    name: result.getValue({
                        name: 'name'
                    })
                });

            });

        });

        let deletedCount = 0;
        let errorCount = 0;

        // Delete existing files
        filesToDelete.forEach(existingFile => {

            try {

                file.delete({
                    id: existingFile.id
                });

                deletedCount++;

                log.debug(
                    'File Deleted',
                    `File: ${existingFile.name}, ID: ${existingFile.id}`
                );

            } catch (error) {

                errorCount++;

                log.error(
                    'File Deletion Error',
                    `File: ${existingFile.name}, ` +
                    `ID: ${existingFile.id}, Error: ${error.message}`
                );

            }

        });

        log.audit(
            'Folder Cleanup Completed',
            `Files found: ${filesToDelete.length}, ` +
            `Deleted: ${deletedCount}, ` +
            `Errors: ${errorCount}`
        );

        // Stop processing if cleanup failed
        if (errorCount > 0) {

            throw new Error(
                `Folder cleanup incomplete. ` +
                `${errorCount} files could not be deleted.`
            );

        }

    };


    /**
     * 2. GET INPUT DATA
     */
    const getInputData = () => {

        const script = runtime.getCurrentScript();

        const searchId = script.getParameter({
            name: 'custscript_source_search_id'
        });

        const folderId = script.getParameter({
            name: 'custscript_dest_folder_id'
        });

        if (!searchId) {
            throw new Error(
                "Missing script parameter: 'custscript_source_search_id'."
            );
        }

        if (!folderId) {
            throw new Error(
                "Missing script parameter: 'custscript_dest_folder_id'."
            );
        }

        // Load saved search before cleaning folder
        const invoiceSearch = search.load({
            id: searchId
        });

        // Delete all existing files
        clearDestinationFolder(folderId);

        log.audit(
            'Input Data Ready',
            `Saved Search: ${searchId}, Folder: ${folderId}`
        );

        return invoiceSearch;

    };


    /**
     * 3. MAP
     * Extract invoice information.
     */
    const map = context => {

        const searchResult = JSON.parse(context.value);

        const recordId = parseInt(searchResult.id, 10);
        const recordType = searchResult.recordType;

        const documentNumber = searchResult.values.tranid;

        context.write({
            key: `${recordId}|${recordType}`,
            value: JSON.stringify({
                recordId,
                recordType,
                documentNumber
            })
        });

    };


    /**
     * 4. REDUCE
     * Generate and save invoice PDFs.
     */
    const reduce = context => {

        const folderId = runtime.getCurrentScript().getParameter({
            name: 'custscript_dest_folder_id'
        });

        if (!folderId) {
            throw new Error(
                "Missing script parameter: 'custscript_dest_folder_id'."
            );
        }

        context.values.forEach(value => {

            const {
                recordId,
                recordType,
                documentNumber
            } = JSON.parse(value);

            try {

                // Generate invoice PDF
                const pdfFile = render.transaction({
                    entityId: recordId
                });

                // Set PDF filename and destination folder
                pdfFile.name = `PDF_${documentNumber}.pdf`;
                pdfFile.folder = Number(folderId);

                // Save PDF to File Cabinet
                const savedFileId = pdfFile.save();

                log.audit(
                    'PDF Created',
                    `Record ID: ${recordId}, ` +
                    `Type: ${recordType}, ` +
                    `Document: ${documentNumber}, ` +
                    `File ID: ${savedFileId}`
                );

            } catch (error) {

                log.error(
                    'PDF Generation Error',
                    `Record ID: ${recordId}, ` +
                    `Document: ${documentNumber}, ` +
                    `Error: ${error.message}`
                );

                throw error;

            }

        });

    };


    /**
     * 5. SUMMARIZE
     * Report execution results.
     */
    const summarize = context => {

        log.audit(
            'Script Execution Complete',
            'Invoice PDF generation process completed.'
        );

        // Input stage errors
        if (context.inputSummary.error) {

            log.error(
                'Input Stage Error',
                context.inputSummary.error
            );

        }

        // Map stage errors
        context.mapSummary.errors.iterator().each((key, error) => {

            log.error(
                `Map Error - ${key}`,
                error
            );

            return true;

        });

        // Reduce stage errors
        context.reduceSummary.errors.iterator().each((key, error) => {

            log.error(
                `Reduce Error - ${key}`,
                error
            );

            return true;

        });

        log.audit(
            'Execution Statistics',
            `Usage: ${context.usage}, ` +
            `Concurrency: ${context.concurrency}, ` +
            `Yields: ${context.yields}`
        );

    };


    return {
        getInputData,
        map,
        reduce,
        summarize
    };

});
