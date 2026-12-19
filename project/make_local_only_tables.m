% MAKE_LOCAL_ONLY_TABLES  LaTeX tables with local-scheme results only.
% Writes paper_review/tables/local_only/*.tex

root=fileparts(fileparts(mfilename('fullpath')));
out=fullfile(root,'paper_review','tables','local_only');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

prices={'Original price','TOU tariff','RTP tariff'};
plabels={'Original','TOU','RTP'};
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};

% price only
fid=fopen(fullfile(out,'price_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{lcccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Price} & \\textbf{$J_\\pi$ [C\\$]} & \\textbf{$J_0$ [C\\$]} & \\textbf{Peak [kW]} & \\textbf{Discharged [kWh]} \\\\\n\\midrule\n');
for ip=1:3
    s=find_scen(R,prices{ip},'M0 (none)','strict'); ml=R(s).metrics_local;
    fprintf(fid,'%s & %.2f & %.2f & %.1f & %.1f \\\\\n',plabels{ip},ml.Jpi,ml.J0,ml.peak,ml.discharged);
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Local-scheme results for the three price cases without a minimum level. $J_\\pi$ is the objective under the tariff that is minimised; $J_0$ is the same schedule evaluated with the original price.}\\label{tab:price_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% minimum level
fid=fopen(fullfile(out,'min_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'\\begin{tabular}{lccccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Scenario} & \\textbf{Mean $E^{\\min}$} & \\textbf{Below} & \\textbf{Cost [C\\$]} & \\textbf{Peak [kW]} & \\textbf{Disch. [kWh]} \\\\\n\\midrule\n');
for im=1:5
    s=find_scen(R,'Original price',mins{im},'strict'); ml=R(s).metrics_local;
    fprintf(fid,'%s & %.2f & %d & %.2f & %.1f & %.1f \\\\\n', ...
        mins{im},R(s).mean_E_min,R(s).n_below_min,ml.J0,ml.peak,ml.discharged);
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Local-scheme results for the minimum battery level with the original price. ``Below min.'' is the number of EVs arriving with $E^0_m<E^{\\min}_m$.}\\label{tab:min_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% combined
fid=fopen(fullfile(out,'combined_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{llccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Price} & \\textbf{Minimum} & \\textbf{$J_\\pi$ [C\\$]} & \\textbf{$J_0$ [C\\$]} & \\textbf{Peak [kW]} \\\\\n\\midrule\n');
for ip=[2 3]
    for im=[1 3 5]
        s=find_scen(R,prices{ip},mins{im},'strict'); ml=R(s).metrics_local;
        fprintf(fid,'%s & %s & %.2f & %.2f & %.1f \\\\\n', ...
            plabels{ip},mins{im},ml.Jpi,ml.J0,ml.peak);
    end
    if ip==2, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Combined price and minimum-level scenarios for the local scheme.}\\label{tab:combined_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% soft vs strict
fid=fopen(fullfile(out,'soft_strict_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{llcc}\n\\toprule\n');
fprintf(fid,'\\textbf{Minimum} & \\textbf{Floor} & \\textbf{Cost [C\\$]} & \\textbf{Peak [kW]} \\\\\n\\midrule\n');
for im=[3 5]
    for fl={'strict','soft'}
        s=find_scen(R,'Original price',mins{im},fl{1}); ml=R(s).metrics_local;
        fprintf(fid,'%s & %s & %.2f & %.1f \\\\\n',mins{im},fl{1},ml.J0,ml.peak);
    end
    if im==3, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Soft arrival-level floor versus strict time-dependent floor for the local scheme.}\\label{tab:soft_strict_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

fprintf('Local-only tables written to %s\n',out);

function s = find_scen(R,price,minname,floor)
    s = find(strcmp({R.price_name},price) & strcmp({R.min_name},minname) ...
             & strcmp({R.floor_mode},floor),1);
    if isempty(s), error('Scenario not found: %s | %s | %s',price,minname,floor); end
end
