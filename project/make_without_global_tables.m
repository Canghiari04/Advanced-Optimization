% MAKE_WITHOUT_GLOBAL_TABLES  LaTeX tables for the no-global report.
% Reads reproduce/extension_results.mat and writes
% paper_review/tables/without_global/*.tex

root=fileparts(fileparts(mfilename('fullpath')));
out=fullfile(root,'paper_review','tables','without_global');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

prices={'Original price','TOU tariff','RTP tariff'};
plabels={'Original','TOU','RTP'};
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};

% ---------------------------------------------------------------- price only
fid=fopen(fullfile(out,'price_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{llcccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Price} & \\textbf{Scheme} & \\textbf{$J_\\pi$ [C\\$]} & \\textbf{$J_0$ [C\\$]} & \\textbf{Peak [kW]} & \\textbf{Discharged [kWh]} \\\\\n\\midrule\n');
for ip=1:3
    s=find_scen(R,prices{ip},'M0 (none)','strict');
    ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'%s & Local & %.2f & %.2f & %.1f & %.1f \\\\\n',plabels{ip},ml.Jpi,ml.J0,ml.peak,ml.discharged);
    fprintf(fid,' & Equal & %.2f & %.2f & %.1f & %.1f \\\\\n',me.Jpi,me.J0,me.peak,me.discharged);
    if ip<3, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Price-only results without the global scheme. $J_\\pi$ is the objective under the tariff that is minimised; $J_0$ is the same schedule evaluated with the original price.}\\label{tab:price_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- minimum level
fid=fopen(fullfile(out,'min_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'\\begin{tabular}{lcccccccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Scenario} & \\textbf{Mean $E^{\\min}$} & \\textbf{Below} & \\multicolumn{2}{c}{\\textbf{Total cost [C\\$]}} & \\multicolumn{2}{c}{\\textbf{Peak [kW]}} & \\textbf{Local} & \\textbf{Equal} \\\\\n');
fprintf(fid,' & \\textbf{[kWh]} & \\textbf{min.} & Local & Equal & Local & Equal & \\textbf{disch.} & \\textbf{viol.} \\\\\n\\midrule\n');
for im=1:5
    s=find_scen(R,'Original price',mins{im},'strict');
    ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'%s & %.2f & %d & %.2f & %.2f & %.1f & %.1f & %.1f & %d \\\\\n', ...
        mins{im},R(s).mean_E_min,R(s).n_below_min,ml.J0,me.J0,ml.peak,me.peak,ml.discharged,me.violations);
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Minimum battery level with the original price, without the global scheme. ``Below min.'' is the number of EVs arriving with $E^0_m<E^{\\min}_m$; the equal-allocation heuristic ignores the floor, so only its violation count changes.}\\label{tab:min_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- combined
fid=fopen(fullfile(out,'combined_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'\\begin{tabular}{llccccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Price} & \\textbf{Minimum} & \\multicolumn{3}{c}{\\textbf{Local}} & \\multicolumn{2}{c}{\\textbf{Equal}} \\\\\n');
fprintf(fid,' & & $J_\\pi$ & $J_0$ & Peak [kW] & $J_0$ & Peak [kW] \\\\\n\\midrule\n');
for ip=[2 3]
    for im=[1 3 5]
        s=find_scen(R,prices{ip},mins{im},'strict');
        ml=R(s).metrics_local; me=R(s).metrics_equal;
        fprintf(fid,'%s & %s & %.2f & %.2f & %.1f & %.2f & %.1f \\\\\n', ...
            plabels{ip},mins{im},ml.Jpi,ml.J0,ml.peak,me.J0,me.peak);
    end
    if ip==2, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Combined price and minimum-level scenarios without the global scheme. The equal-allocation schedule does not react to the minimum level.}\\label{tab:combined_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- soft vs strict
fid=fopen(fullfile(out,'soft_strict_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'\\begin{tabular}{llccccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Minimum} & \\textbf{Floor} & \\multicolumn{2}{c}{\\textbf{Total cost [C\\$]}} & \\multicolumn{2}{c}{\\textbf{Peak [kW]}} & \\textbf{Equal} \\\\\n');
fprintf(fid,' & & Local & Equal & Local & Equal & \\textbf{viol.} \\\\\n\\midrule\n');
for im=[3 5]
    for fl={'strict','soft'}
        s=find_scen(R,'Original price',mins{im},fl{1});
        ml=R(s).metrics_local; me=R(s).metrics_equal;
        fprintf(fid,'%s & %s & %.2f & %.2f & %.1f & %.1f & %d \\\\\n', ...
            mins{im},fl{1},ml.J0,me.J0,ml.peak,me.peak,me.violations);
    end
    if im==3, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Soft arrival-level floor versus strict time-dependent floor without the global scheme.}\\label{tab:soft_strict_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

fprintf('No-global tables written to %s\n',out);

function s = find_scen(R,price,minname,floor)
    s = find(strcmp({R.price_name},price) & strcmp({R.min_name},minname) ...
             & strcmp({R.floor_mode},floor),1);
    if isempty(s), error('Scenario not found: %s | %s | %s',price,minname,floor); end
end
