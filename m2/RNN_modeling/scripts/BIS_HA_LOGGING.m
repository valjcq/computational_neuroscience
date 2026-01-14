function BIS_HA_LOGGING(csvPath, S_BIS, extra)
% BIS_HA_LOGGING
% Append one line of bistability metrics to CSV. Creates header if file absent.
% Updated to match BIS_HA_ANALYSIS output fields (aligned with FIGURES_PLAN.md).

    if nargin < 3
        extra = struct();
    end
    if ~isfield(extra, 'IFF'); extra.IFF = NaN; end
    if ~isfield(extra, 'rho_EI'); extra.rho_EI = NaN; end

    % Build header and row data; aligned with BIS_HA_ANALYSIS output
    header_full = {'nhA', 'wha', 'IFF', 'rho_EI', ...
                   'f_spont', 'f_persistent', 'f_post_OFF', 'f_rest', ...
                   'spontaneous_detected', 'persistent_detected', 'off_recovery', 'saturated'};
    data_full = {S_BIS.n_hA, S_BIS.w_hA, extra.IFF, extra.rho_EI, ...
                 S_BIS.f_spont, S_BIS.f_persistent, S_BIS.f_post_OFF, S_BIS.f_rest, ...
                 S_BIS.spontaneous_detected, S_BIS.persistent_detected, S_BIS.off_recovery, S_BIS.saturated};

    isNew = ~exist(csvPath, 'file');
    fid = fopen(csvPath, 'a');
    if fid == -1
        error('Cannot open CSV path: %s', csvPath);
    end
    cleaner = onCleanup(@() fclose(fid));

    % Decide which columns to write based on existing header (if any)
    if isNew
        header = header_full;
    else
        % Read first line to detect columns
        fidr = fopen(csvPath, 'r');
        firstLine = fgetl(fidr);
        fclose(fidr);
        if ischar(firstLine)
            existingCols = strsplit(strtrim(firstLine), ',');
        else
            existingCols = {};
        end
        if isempty(existingCols)
            header = header_full;
        else
            header = existingCols;
        end
    end

    % If new file, write header
    if isNew
        for i = 1:numel(header)
            fprintf(fid, '%s', header{i});
            if i < numel(header)
                fprintf(fid, ',');
            else
                fprintf(fid, '\n');
            end
        end
    end

    keys = header_full;
    vals = data_full;
    for i = 1:numel(header)
        % find index in keys
        idx = find(strcmp(keys, header{i}), 1);
        if isempty(idx)
            % Preserve compatibility with legacy columns (e.g., f_off_pulse, f_on_pulse)
            val = NaN;
        else
            val = vals{idx};
        end
        if ischar(val)
            fprintf(fid, '%s', val);
        elseif isstring(val)
            fprintf(fid, '%s', char(val));
        elseif isnumeric(val)
            if isscalar(val)
                fprintf(fid, '%.6g', val);
            else
                fprintf(fid, '"%s"', mat2str(val));
            end
        else
            fprintf(fid, '"%s"', '');
        end
        if i < numel(header)
            fprintf(fid, ',');
        else
            fprintf(fid, '\n');
        end
    end
end
