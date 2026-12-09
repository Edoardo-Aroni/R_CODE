/**
 * Business scope:
 * - Delete all files in the specified folder.
 * - Execute the saved search.
 * - For each record, generate the PDF document.
 * - Save it in a specific folder in the file cabinet.
 * - Save a CSV file with log entries, including document date and number, in the same folder with a datestamped filename.
 *
 * Date                 Author                      Comments
 * 08 Dec 2026          Edoardo Aroni                 Converted to Map/Reduce Script
 *
 * @NApiVersion 2.1
 * @NScriptType MapReduceScript
 */
define(['N/render', 'N/file', 'N/search', 'N/record', 'N/runtime', 'N/log'], 
    (render, file, search, record, runtime, log) => {

    const getInputData = () => {
        const searchId = runtime.getCurrentScript().getParameter({ name: 'custscript_source_search_id' });

        if (!searchId) {
            throw new Error("Missing script parameter: 'custscript_source_search_id'.");
        }

        // Load and return the saved search results
        return search.load({ id: searchId });
    };

    const map = context => {
        const searchResult = JSON.parse(context.value);

        const recordId = parseInt(searchResult.id, 10);
        const recordType = searchResult.recordType;
        const documentDate = searchResult.values.trandate;
        const documentNumber = searchResult.values.tranid;

        // Prepare the data for PDF generation and logging
        context.write({
            key: `${recordId}|${recordType}`,
            value: {
                recordId,
                recordType,
                documentDate,
                documentNumber
            }
        });
    };

    const reduce = context => {
        const folderId = runtime.getCurrentScript().getParameter({ name: 'custscript_dest_folder_id' });

        if (!folderId) {
            throw new Error("Missing script parameter: 'custscript_dest_folder_id'.");
        }

        let logEntries = [];

        context.values.forEach(value => {
            const { recordId, recordType, documentDate, documentNumber } = JSON.parse(value);
            let logMessage;

            try {
                // Generate the PDF
                const pdfFile = render.transaction({
                    entityId: recordId,
                    recordType: recordType
                });

                const savedFileId = file.create({
                    name: `PDF_${documentNumber}.pdf`,
                    fileType: file.Type.PDF,
                    contents: pdfFile.getContents(),
                    folder: folderId
                }).save();

                logMessage = `PDF for record ID ${recordId} (Type: ${recordType}) saved with file ID ${savedFileId}`;
                log.audit("PDF Created", logMessage);

            } catch (error) {
                logMessage = `Error generating PDF for record ID ${recordId} (Type: ${recordType}): ${error.message}`;
                log.error("PDF Generation Error", logMessage);
            }

            // Add log entry for CSV
            logEntries.push({
                recordId,
                recordType,
                documentDate,
                documentNumber
            });
        });

        // Write log entries to the output stage
        context.write({
            key: folderId,
            value: logEntries
        });
    };

    const summarize = context => {
        const folderId = runtime.getCurrentScript().getParameter({ name: 'custscript_dest_folder_id' });

        if (!folderId) {
            throw new Error("Missing script parameter: 'custscript_dest_folder_id'.");
        }

        let allLogEntries = [];

        // Collect all log entries from reduce stage
        context.output.iterator().each((key, value) => {
            allLogEntries = allLogEntries.concat(JSON.parse(value));
            return true;
        });

        // Create CSV content
        let csvContent = 'Record ID,Record Type,Document Date,Document Number\n';
        allLogEntries.forEach(entry => {
            csvContent += `${entry.recordId},${entry.recordType},${entry.documentDate},${entry.documentNumber}\n`;
        });

        // Create a datestamp in YYYYMMDD format
        const datestamp = new Date().toISOString().split('T')[0].replace(/-/g, '');

        try {
            const csvFileId = file.create({
                name: `PDF_creation_log_entries_${datestamp}.csv`,
                fileType: file.Type.CSV,
                contents: csvContent,
                folder: folderId
            }).save();

            log.audit("CSV Created", `CSV log file created with file ID ${csvFileId}`);
        } catch (error) {
            log.error("CSV Creation Error", `An error occurred while creating the CSV log file: ${error.message}`);
        }

        log.audit("Script Execution Complete", `Processed all records. Logs saved in folder ID ${folderId}.`);
    };

    return { getInputData, map, reduce, summarize };
});