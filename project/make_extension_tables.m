% MAKE_EXTENSION_TABLES  LaTeX tables for the A3/A4/A5 report.
% Reads reproduce/extension_results.mat and writes paper_review/tables/*.tex

root=fileparts(fileparts(mfilename('fullpath')));
out=fullfile(root,'paper_review','tables');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

% ---------------------------------------------------------------- price results (M0)
fid=fopen(fullfile(out,'price_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{llcccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Price} & \\textbf{Scheme} & \\textbf{$J_\\pi$ [C\\$]} & \\textbf{$J_0$ [C\\$]} & \\textbf{Peak [kW]} & \\textbf{Discharged [kWh]} \\\\\n\\midrule\n');
prices={'Original price','TOU tariff','RTP tariff'};
plabels={'Original','TOU','RTP'};
for ip=1:3
    s=find_scen(R,prices{ip},'M0 (none)','strict');
    mg=R(s).metrics_global; ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'%s & Global & %.2f & %.2f & %.1f & %.1f \\\\\n',plabels{ip},mg.Jpi,mg.J0,mg.peak,mg.discharged);
    fprintf(fid,' & Local & %.2f & %.2f & %.1f & %.1f \\\\\n',ml.Jpi,ml.J0,ml.peak,ml.discharged);
    fprintf(fid,' & Equal & %.2f & %.2f & %.1f & %.1f \\\\\n',me.Jpi,me.J0,me.peak,me.discharged);
    if ip<3, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Price extension without a minimum battery level. $J_\\pi$ is the objective under the tariff that is minimised; $J_0$ is the same schedule evaluated with the original price.}\\label{tab:price_results}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- minimum level results
fid=fopen(fullfile(out,'min_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n\\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'\\begin{tabular}{lcccccccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Scenario} & \\textbf{Mean $E^{\\min}$} & \\textbf{Below} & \\multicolumn{3}{c}{\\textbf{Total cost [C\\$]}} & \\multicolumn{2}{c}{\\textbf{Peak [kW]}} & \\textbf{Equal} \\\\\n');
fprintf(fid,' & \\textbf{[kWh]} & \\textbf{min.} & Global & Local & Equal & Global & Local & \\textbf{viol.} \\\\\n\\midrule\n');
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};
mlabels={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};
for im=1:5
    s=find_scen(R,'Original price',mins{im},'strict');
    mg=R(s).metrics_global; ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'%s & %.2f & %d & %.2f & %.2f & %.2f & %.1f & %.1f & %d \\\\\n', ...
        mlabels{im},R(s).mean_E_min,R(s).n_below_min,mg.J0,ml.J0,me.J0,mg.peak,ml.peak,me.violations);
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Minimum battery level with the original price. ``Below min.'' is the number of EVs arriving with $E^0_m<E^{\\min}_m$; ``Equal viol.'' is the number of EV-interval pairs in which the equal-allocation heuristic violates the strict floor.}\\label{tab:min_results}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- combined results
fid=fopen(fullfile(out,'combined_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{llcccccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Price} & \\textbf{Minimum} & \\multicolumn{2}{c}{\\textbf{Global}} & \\multicolumn{2}{c}{\\textbf{Local}} & \\multicolumn{2}{c}{\\textbf{Peak [kW]}} \\\\\n');
fprintf(fid,' & & $J_\\pi$ & $J_0$ & $J_\\pi$ & $J_0$ & Global & Local \\\\\n\\midrule\n');
for ip=[2 3]
    pname=prices{ip};
    for im=[1 3 5]
        s=find_scen(R,pname,mins{im},'strict');
        mg=R(s).metrics_global; ml=R(s).metrics_local;
        fprintf(fid,'%s & %s & %.2f & %.2f & %.2f & %.2f & %.1f & %.1f \\\\\n', ...
            plabels{ip},mlabels{im},mg.Jpi,mg.J0,ml.Jpi,ml.J0,mg.peak,ml.peak);
    end
    if ip==2, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Combined price and minimum-level scenarios.}\\label{tab:combined_results}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- soft vs strict
fid=fopen(fullfile(out,'soft_strict_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{llcccccc}\n\\toprule\n');
fprintf(fid,'\\textbf{Minimum} & \\textbf{Floor} & \\multicolumn{3}{c}{\\textbf{Total cost [C\\$]}} & \\multicolumn{2}{c}{\\textbf{Peak [kW]}} & \\textbf{Equal} \\\\\n');
fprintf(fid,' & & Global & Local & Equal & Global & Local & \\textbf{viol.} \\\\\n\\midrule\n');
for im=[3 5]
    for fl={'strict','soft'}
        s=find_scen(R,'Original price',mins{im},fl{1});
        mg=R(s).metrics_global; ml=R(s).metrics_local; me=R(s).metrics_equal;
        fprintf(fid,'%s & %s & %.2f & %.2f & %.2f & %.1f & %.1f & %d \\\\\n', ...
            mlabels{im},fl{1},mg.J0,ml.J0,me.J0,mg.peak,ml.peak,me.violations);
    end
    if im==3, fprintf(fid,'\\midrule\n'); end
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Soft arrival-level floor versus strict time-dependent floor.}\\label{tab:soft_strict}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- price scaling
fid=fopen(fullfile(out,'price_scale.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n\\centering\n\\footnotesize\n');
fprintf(fid,'\\begin{tabular}{lccc}\n\\toprule\n\\textbf{Price factor $\\alpha$} & \\textbf{Global [C\\$]} & \\textbf{Local [C\\$]} & \\textbf{Equal [C\\$]} \\\\\n\\midrule\n');
alpha=[0.5 0.75 1 1.25 1.5 2];
cost=[237.2558 240.6024 261.8818];
for i=1:numel(alpha)
    fprintf(fid,'%.2f & %.2f & %.2f & %.2f \\\\\n',alpha(i),alpha(i)*cost(1),alpha(i)*cost(2),alpha(i)*cost(3));
end
fprintf(fid,'\\bottomrule\n\\end{tabular}\n');
fprintf(fid,'\\caption{Uniform scaling of all electricity prices. The objective scales by $\\alpha$ and the optimal schedule is unchanged.}\\label{tab:price_scale}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

fprintf('Tables written to %s\n',out);

function s = find_scen(R,price,minname,floor)
    s = find(strcmp({R.price_name},price) & strcmp({R.min_name},minname) ...
             & strcmp({R.floor_mode},floor),1);
    if isempty(s), error('Scenario not found: %s | %s | %s',price,minname,floor); end
end
