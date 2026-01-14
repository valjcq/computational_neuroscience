function BIS_PLOT_REGIME_MAPS(csv_path)
% BIS_PLOT_REGIME_MAPS
% Compose six maps (binary and frequency + combined regime) over (n_hA, w_hA)
% using bistability CSV: f_spont, f_persistent, optionally f_rest,
% off_recovery, saturated. Classifies regimes per specified thresholds.

    if nargin < 1 || isempty(csv_path)
        scriptDir = fileparts(mfilename('fullpath'));
        projectDir = fileparts(scriptDir);
        csv_path = fullfile(projectDir, 'results', 'rho_EI_5_IFF_1.10_zoom.csv');
    end
    if ~exist(csv_path, 'file')
        error('CSV not found: %s', csv_path);
    end

    T = readtable(csv_path);

    nhA_vals = unique(T.nhA)';
    wha_vals = unique(T.wha)';
    nhA_vals = nhA_vals(isfinite(nhA_vals));
    wha_vals = wha_vals(isfinite(wha_vals));
    
    if isempty(nhA_vals) || isempty(wha_vals)
        error('No valid nhA or wha values found in CSV.');
    end
    
    [Nh, Nw] = deal(numel(nhA_vals), numel(wha_vals));
    
    fprintf('Plotting regime maps: %d nhA values x %d wha values\n', Nh, Nw);
    fprintf('nhA range: [%g, %g], wha range: [%g, %g]\n', ...
        min(nhA_vals), max(nhA_vals), min(wha_vals), max(wha_vals));

    % Plot styling
    fontAxis = 30;
    fontTitle = 26;

    function Mtx = grid(metric)
        if ~ismember(metric, T.Properties.VariableNames)
            Mtx = nan(Nh, Nw);
            return;
        end
        Mtx = nan(Nh, Nw);
        for a = 1:Nh
            for b = 1:Nw
                mask = (T.nhA == nhA_vals(a)) & (T.wha == wha_vals(b));
                vals = T.(metric)(mask);
                if ~isempty(vals)
                    Mtx(a, b) = mean(vals);
                end
            end
        end
    end

    M_fSp = grid('f_spont');
    M_fP  = grid('f_persistent');
    M_fPostOFF = grid('f_post_OFF');  % Recovery measurement at 1450 ms

    % Rest frequency (baseline, non-HA excitatory). Fallback to NaN if missing.
    M_fRest = grid('f_rest');

    M_spontBin = grid('spontaneous_detected');
    M_spontBin(isnan(M_spontBin)) = 0;

    M_persistBin = (M_fP > (M_fSp + 5.0));
    M_persistBin(isnan(M_persistBin)) = 0;

    M_offRecBin = (abs(M_fPostOFF - M_fSp) <= 2.5);
    M_offRecBin(isnan(M_offRecBin)) = 0;

    M_saturatedBin = (M_fP > 100.0);
    M_saturatedBin_50 = (M_fP > 50.0);

    % Fixed color scale for all frequency maps (consistent across all CSVs)
    freqClim = [0, 50];  % Fixed scale up to 50 Hz

    [satR, satC] = find(M_saturatedBin);  % cache saturated coordinates

    % ===== COMPUTE AVERAGE DIFFERENCE BETWEEN PERSISTENT AND SPONTANEOUS =====
    % Exclude saturated states
    M_diff = M_fP - M_fSp;  % Difference: f_persistent - f_spontaneous
    M_diff_nonsat = M_diff;
    M_diff_nonsat(M_saturatedBin) = NaN;  % Exclude saturated states
    
    % Count valid cases (non-NaN, non-sa
    
    valid_mask = ~isnan(M_diff_nonsat) & isfinite(M_diff_nonsat);
    n_valid = sum(valid_mask(:));
    onsat(valid_mask));
        std_diff = std(M_diff_nonsat(valid_mask));
        min_diff = min(M_diff_nonsat(valid_mask));
        max_diff = max(M_diff_nonsat(valid_mask));
        
        fprintf('\n========== SPONTANEOUS-PERSISTENT DIFFERENCE ANALYSIS ==========\n');
        fprintf('CSV file: %s\n', csv_path);
        fprintf('Number of valid cases (excluding saturated): %d / %d\n', n_valid, Nh*Nw);
        fprintf('Average difference (f_P - f_Sp): %.4f Hz\n', avg_diff);
        fprintf('Std deviation: %.4f Hz\n', std_diff);
        fprintf('Min difference: %.4f Hz\n', min_diff);
        fprintf('Max difference: %.4f Hz\n', max_diff);
        fprintf('================================================================\n\n');
    else
        fprintf('\n[WARNING] No valid cases found for difference analysis.\n\n');
    end

    % Regime classification map codes (see FIGURES_PLAN.md for criteria):
    % 0 = Silent (black): fSp == 0 and fP == 0
    % 1 = Spontaneous only (green): spontaneous baseline, no persistent elevation
    % 2 = Bistable (orange): spontaneous baseline + persistent state + proper OFF recovery
    % 3 = Non-spontaneous activity (yellow): activity present but NOT spontaneous (fSp >= fRest + 2.5)
    % 4 = Persistent only (red): persistent elevation without spontaneous baseline
    % 5 = Saturated (violet): fP > 100 Hz (overrides all others)
    M_regime = zeros(Nh, Nw);
    for a = 1:Nh
        for b = 1:Nw
            if M_saturatedBin(a, b)
                M_regime(a, b) = 5;  % Saturated overrides all
            elseif (M_fSp(a, b) == 0) && (M_fP(a, b) == 0)
                M_regime(a, b) = 0;  % Silent
            elseif M_spontBin(a, b) && M_persistBin(a, b) && M_offRecBin(a, b)
                M_regime(a, b) = 2;  % Bistable (spontaneous baseline + proper ON/OFF switching)
            elseif M_spontBin(a, b) && ~M_persistBin(a, b)
                M_regime(a, b) = 1;  % Spontaneous only (baseline activity, no persistent elevation)
            elseif ~M_spontBin(a, b) && (M_fSp(a, b) > 0 || M_fP(a, b) > 0)
                % Activity exists but NOT spontaneous (elevated above rest)
                if M_persistBin(a, b)
                    M_regime(a, b) = 4;  % Persistent only (persistent elevation without spontaneous)
                else
                    M_regime(a, b) = 3;  % Non-spontaneous activity (not persistent either)
                end
            else
                M_regime(a, b) = 0;  % Default to silent if nothing matches
            end
        end
    end

            % Figure 1: Frequencies (saturated overplotted in red)
            figure('Name', 'HA Regime Maps: Frequencies');
            t_freq = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

        % High-contrast multi-hue map (dark blue → cyan → yellow → red → purple)
        anchorCols = [0.00 0.00 0.35;
                      0.00 0.40 0.95;
                      0.00 0.85 0.80;
                      0.95 0.80 0.10;
                      0.90 0.30 0.10;
                      0.65 0.00 0.55];
        xAnchors = linspace(0, 1, size(anchorCols, 1));
        baseMap = interp1(xAnchors, anchorCols, linspace(0, 1, 256), 'pchip');
        freqCmap = [1 1 1; baseMap]; % prepend white for NaNs

        % Spontaneous Frequency
        M_fSp_plot = M_fSp; M_fSp_plot(M_saturatedBin) = NaN;
        nexttile(t_freq); imagesc(wha_vals, nhA_vals, M_fSp_plot); set(gca,'YDir','normal','FontSize',fontAxis,'CLim',freqClim);
        hold on; if ~isempty(satR), scatter(wha_vals(satC), nhA_vals(satR), 60, 's', 'filled', 'MarkerFaceColor', [0.8 0 0], 'MarkerEdgeColor', 'none'); end; hold off;
        xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('fSp (Hz)','FontSize',fontTitle);
        colormap(gca, freqCmap); cbar = colorbar; cbar.FontSize = fontAxis;

        % Persistent Frequency
        M_fP_plot = M_fP; M_fP_plot(M_saturatedBin) = NaN;
        nexttile(t_freq); imagesc(wha_vals, nhA_vals, M_fP_plot); set(gca,'YDir','normal','FontSize',fontAxis,'CLim',freqClim);
        hold on; if ~isempty(satR), scatter(wha_vals(satC), nhA_vals(satR), 60, 's', 'filled', 'MarkerFaceColor', [0.8 0 0], 'MarkerEdgeColor', 'none'); end; hold off;
        xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('fP (Hz)','FontSize',fontTitle);
        colormap(gca, freqCmap); cbar = colorbar; cbar.FontSize = fontAxis;

        % Post-OFF Frequency
        M_fPostOFF_plot = M_fPostOFF; M_fPostOFF_plot(M_saturatedBin) = NaN;
        nexttile(t_freq); imagesc(wha_vals, nhA_vals, M_fPostOFF_plot); set(gca,'YDir','normal','FontSize',fontAxis,'CLim',freqClim);
        hold on; if ~isempty(satR), scatter(wha_vals(satC), nhA_vals(satR), 60, 's', 'filled', 'MarkerFaceColor', [0.8 0 0], 'MarkerEdgeColor', 'none'); end; hold off;
        xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('f_{post-OFF} (Hz)','FontSize',fontTitle);
        colormap(gca, freqCmap); cbar = colorbar; cbar.FontSize = fontAxis;

        % Rest Frequency (non-HA baseline)
        M_fRest_plot = M_fRest; M_fRest_plot(M_saturatedBin) = NaN;
        nexttile(t_freq); imagesc(wha_vals, nhA_vals, M_fRest_plot); set(gca,'YDir','normal','FontSize',fontAxis,'CLim',freqClim);
        hold on; if ~isempty(satR), scatter(wha_vals(satC), nhA_vals(satR), 60, 's', 'filled', 'MarkerFaceColor', [0.8 0 0], 'MarkerEdgeColor', 'none'); end; hold off;
        xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('fRest (Hz)','FontSize',fontTitle);
        colormap(gca, freqCmap); cbar = colorbar; cbar.FontSize = fontAxis;

            % Figure 2: Binary metrics
            figure('Name', 'HA Regime Maps: Binary Metrics');
            t_bin = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

            nexttile(t_bin); imagesc(wha_vals, nhA_vals, double(M_spontBin), [0, 1]); set(gca,'YDir','normal','FontSize',fontAxis);
            xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('Spontaneous (binary)','FontSize',fontTitle);
            colormap(gca, [0.9 0.9 0.9; 0.0 0.7 0.0]); cbar = colorbar('Ticks',[0.25,0.75],'TickLabels',{'No','Yes'}); cbar.FontSize = fontAxis;

            nexttile(t_bin); imagesc(wha_vals, nhA_vals, double(M_persistBin), [0, 1]); set(gca,'YDir','normal','FontSize',fontAxis);
            xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('Persistent (binary)','FontSize',fontTitle);
            colormap(gca, [0.9 0.9 0.9; 0.8 0.0 0.0]); cbar = colorbar('Ticks',[0.25,0.75],'TickLabels',{'No','Yes'}); cbar.FontSize = fontAxis;

            nexttile(t_bin); imagesc(wha_vals, nhA_vals, double(M_offRecBin), [0, 1]); set(gca,'YDir','normal','FontSize',fontAxis);
            xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('OFF Recovery (binary)','FontSize',fontTitle);
            colormap(gca, [0.9 0.9 0.9; 0.0 0.5 1.0]); cbar = colorbar('Ticks',[0.25,0.75],'TickLabels',{'No','Yes'}); cbar.FontSize = fontAxis;

            nexttile(t_bin); imagesc(wha_vals, nhA_vals, double(M_saturatedBin), [0, 1]); set(gca,'YDir','normal','FontSize',fontAxis);
            xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('Saturated (binary)','FontSize',fontTitle);
            colormap(gca, [0.9 0.9 0.9; 0.5 0.0 0.7]); cbar = colorbar('Ticks',[0.25,0.75],'TickLabels',{'No','Yes'}); cbar.FontSize = fontAxis;

            % Figure 3: Regime summary (standalone)
            figure('Name', 'HA Regime Map: Summary');
                imagesc(wha_vals, nhA_vals, M_regime, [0, 5]); set(gca,'YDir','normal','FontSize',fontAxis);
                xlabel('w_{hA}','FontSize',fontAxis); ylabel('n_{hA}','FontSize',fontAxis); title('Regime (combined)','FontSize',fontTitle);
            cmap = [0.1 0.1 0.1;      % 0 dark gray (Silent)
                    0.0 0.55 0.0;    % 1 green (Spontaneous only)
                    1.0 0.72 0.35;   % 2 light orange (Bistable)
                    1.0 1.0 0.0;     % 3 yellow (Non-spontaneous activity)
                    0.85 0.35 0.35;  % 4 soft red (Persistent only)
                    0.75 0.55 0.85]; % 5 pastel violet (Saturated)
            colormap(gca, cmap);
            cbar = colorbar;
                cbar.FontSize = fontAxis;
            cbar.Ticks = [0.417, 1.25, 2.083, 2.917, 3.75, 4.583];
            cbar.TickLabels = {'Silent', 'Spont.', 'Bistable', 'Non-spont', 'Persist.', 'Saturated'};

end
