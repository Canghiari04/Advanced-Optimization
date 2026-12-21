% MAKE_OUTPUTS  All report figures and LaTeX tables.
% Reads reproduce/extension_results.mat (from run_extensions) and
% reproduce/results.mat (from G_Main_cvx) and writes to paper_review/.

root = fileparts(fileparts(mfilename('fullpath')));

%========================================================================
%% make_figures
%========================================================================
clearvars -except root; close all;

if isfile(fullfile(root,'reproduce','results.mat'))
    R=load(fullfile(root,'reproduce','results.mat'));
    out=fullfile(root,'paper_review','figures');
    if ~exist(out,'dir'), mkdir(out); end

    % one style per scheme, close to the paper
    c_base=[0.80 0.50 0.10];
    c_glb=[0 0 0];
    c_loc=[0 0.30 0.85];
    c_eq=[0.20 0.65 0.20];
    hours=1:R.num_slot;

    % like Fig. 4: real vs forecasted base load
    f=figure('Theme','light','Units','centimeters','Position',[2 2 14 6]);
    plot(hours,R.L_b_mic,'-','Color','k','LineWidth',1.5); hold on;
    plot(hours,R.P_L_b_mic,'--','Color',c_loc,'LineWidth',1.5);
    grid on; xlim([1 24]); xticks(0:3:24);
    xlabel('Time [h]'); ylabel('Load [kW]');
    legend('Real base load','Forecasted base load','Location','southeast');
    save_fig(f,out,'base_load');

    % like Fig. 5: charging load and total load
    f=figure('Theme','light','Units','centimeters','Position',[2 2 14 12]);
    tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
    nexttile;
    plot(hours,R.zz(:,1),'-','Color',c_glb,'LineWidth',1.5); hold on;
    plot(hours,R.zz(:,2),'--','Color',c_loc,'LineWidth',1.5);
    plot(hours,R.zz(:,3),':','Color',c_eq,'LineWidth',2);
    yline(0,'Color',[0.5 0.5 0.5]);
    grid on; xlim([1 24]); xticks(0:3:24);
    ylabel('Charging load [kW]'); title('(a)','FontWeight','normal');
    legend('Globally optimal','Locally optimal','Equal allocation','Location','northwest');
    nexttile;
    plot(hours,R.yy(:,1),'-.','Color',c_base,'LineWidth',1.5); hold on;
    plot(hours,R.yy(:,2),'-','Color',c_glb,'LineWidth',1.5);
    plot(hours,R.yy(:,3),'--','Color',c_loc,'LineWidth',1.5);
    plot(hours,R.yy(:,4),':','Color',c_eq,'LineWidth',2);
    grid on; xlim([1 24]); xticks(0:3:24);
    xlabel('Time [h]'); ylabel('Total load [kW]'); title('(b)','FontWeight','normal');
    legend('Base load','Globally optimal','Locally optimal','Equal allocation','Location','southeast');
    save_fig(f,out,'load_profiles');

    % like Fig. 6: energy and charging power of EV 19
    ev=19;
    f=figure('Theme','light','Units','centimeters','Position',[2 2 14 12]);
    tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
    nexttile;
    plot(0:R.num_slot,R.v_Energy_variation(ev,:),'-','Color',c_glb,'LineWidth',1.5); hold on;
    plot(0:R.num_slot,R.Energy_variation(ev,:),'--','Color',c_loc,'LineWidth',1.5);
    plot(0:R.num_slot,R.N_Energy_variation(ev,:),':','Color',c_eq,'LineWidth',2);
    grid on; xlim([0 24]); xticks(0:3:24); ylim([0 R.Cap_battery_org]);
    ylabel('Energy [kWh]'); title('(a)','FontWeight','normal');
    legend('Globally optimal','Locally optimal','Equal allocation','Location','northwest');
    nexttile;
    b=bar(hours,[R.v_x_Matrix(ev,:)' R.x_Matrix(ev,:)' R.N_x_Matrix(ev,:)'],'grouped');
    b(1).FaceColor=c_glb; b(2).FaceColor=c_loc; b(3).FaceColor=c_eq;
    grid on; xlim([0.5 24.5]); xticks(0:3:24);
    xlabel('Time [h]'); ylabel('Charging power [kW]'); title('(b)','FontWeight','normal');
    legend('Globally optimal','Locally optimal','Equal allocation','Location','northwest');
    save_fig(f,out,'ev19');
else
    warning('reproduce/results.mat not found, skipping make_figures');
end

%========================================================================
%% make_sensitivity_figures
%========================================================================
clearvars -except root; close all;

if isfile(fullfile(root,'reproduce','results.mat'))
    out=fullfile(root,'paper_review','figures');

    % we changed P_max in G_Main_cvx.m (line 162), ran it and copied the results here
    P_max_values=[3 3.7 5 7.4 11 22];  % 5 kW is the paper's value

    % total cost [C$]: global, local, equal
    C=[243.13 244.80 261.88
       240.27 242.56 261.88
       237.26 240.60 261.88
       234.88 239.30 261.88
       233.90 241.14 261.88
       233.41 242.05 261.88];

    % peak of the total load [kW]
    P=[1490 1539 1595
       1480 1539 1595
       1470 1541 1595
       1459 1565 1595
       1458 1646 1595
       1457 1688 1595];
    peak_base=1505;

    % equal allocation exceeds P_max for 3 and 3.7 kW (its rates reach 4.76 kW)
    ok=P_max_values>4.76;

    % total load of the local scheme (yy(:,3) in G_Main_cvx.m)
    L_loc_37=[1038.2 939.6 997.7 1047.4 1091.9 1102.5 1088.9 1183.8 1280.7 1336.4 1424.3 1516.6 ...
              1539.1 1497.1 1490.8 1465.3 1433.2 1419.7 1408.0 1493.3 1506.2 1505.9 1460.2 1295.2];
    L_loc_5 =[1020.5 931.6 1002.6 1053.3 1099.9 1116.5 1116.2 1188.9 1280.2 1333.0 1424.5 1511.7 ...
              1535.4 1488.9 1481.4 1452.0 1419.8 1400.1 1379.6 1464.2 1481.5 1481.8 1540.8 1357.6];
    L_loc_22=[975.3 939.8 1010.0 1060.7 1107.6 1128.1 1185.5 1200.8 1270.5 1318.1 1429.2 1510.7 ...
              1512.6 1470.4 1463.3 1433.4 1397.9 1374.7 1323.8 1400.1 1427.8 1413.1 1520.7 1687.8];

    % base load
    R=load(fullfile(root,'reproduce','results.mat'),'L_b_mic');
    L_b=R.L_b_mic;

    % same styles as in make_figures.m
    c_base=[0.80 0.50 0.10];
    c_s={[0 0 0],[0 0.30 0.85],[0.20 0.65 0.20]};
    ls_s={'-o','--s',':^'};
    names={'Globally optimal','Locally optimal','Equal allocation'};

    % cost and peak vs P_max
    f=figure('Theme','light','Units','centimeters','Position',[2 2 14 11]);
    tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
    nexttile; hold on;
    for s=1:2
        plot(P_max_values,C(:,s),ls_s{s},'Color',c_s{s},'MarkerFaceColor',c_s{s},'LineWidth',1.5);
    end
    plot(P_max_values(ok),C(ok,3),ls_s{3},'Color',c_s{3},'MarkerFaceColor',c_s{3},'LineWidth',1.5);
    plot(P_max_values(~ok),C(~ok,3),'^','Color',c_s{3},'LineWidth',1.5);
    grid on; xticks(P_max_values); ylim([215 266]); ylabel('Total cost [C$]'); title('(a)','FontWeight','normal');
    legend([names {'Equal allocation (exceeds P^{max})'}],'Location','south','NumColumns',2);
    nexttile; hold on;
    for s=1:3
        plot(P_max_values,P(:,s),ls_s{s},'Color',c_s{s},'MarkerFaceColor',c_s{s},'LineWidth',1.5);
    end
    yline(peak_base,'-.','Color',c_base,'LineWidth',1.5);
    grid on; xticks(P_max_values); xlabel('P^{max} [kW]'); ylabel('Peak load [kW]'); title('(b)','FontWeight','normal');
    legend([names {'Base load'}],'Location','northwest');
    save_fig(f,out,'sens_pmax');

    % total load of the local scheme for a few P_max values
    f=figure('Theme','light','Units','centimeters','Position',[2 2 14 6.5]);
    hold on;
    plot(1:24,L_b,'-.','Color',c_base,'LineWidth',1.5);
    plot(1:24,L_loc_37,'--','Color',[0.65 0.65 0.85],'LineWidth',1.5);
    plot(1:24,L_loc_5,'--','Color',[0.30 0.30 0.85],'LineWidth',1.5);
    plot(1:24,L_loc_22,'--','Color',[0 0 0.85],'LineWidth',1.5);
    grid on; xlim([1 24]); xticks(0:3:24); ylim([800 1900]);
    xlabel('Time [h]'); ylabel('Total load [kW]');
    legend({'Base load','P^{max} = 3.7 kW','P^{max} = 5 kW','P^{max} = 22 kW'},'Location','northwest','NumColumns',2);
    save_fig(f,out,'sens_profiles');
else
    warning('reproduce/results.mat not found, skipping make_sensitivity_figures');
end

%========================================================================
%% make_extension_figures
%========================================================================
clearvars -except root; close all;

out  = fullfile(root,'paper_review','figures');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

hours = 1:P.num_slot;
E0 = EV_info(:,3);
base = L_b_mic(:);

% same colours everywhere
c_base=[0.80 0.50 0.10];
c_orig=[0 0 0];
c_tou =[0 0.30 0.85];
c_rtp =[0.85 0.20 0.10];
c_loc =[0 0.30 0.85];
c_eq  =[0.20 0.65 0.20];
c_soft=[0.55 0.20 0.65];

%% price profiles
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 10]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(hours,delta_tou,'-o','Color',c_tou,'MarkerFaceColor',c_tou,'LineWidth',1.4);
yline(0,'Color',[0.5 0.5 0.5]);
grid on; xlim([1 24]); xticks(0:3:24);
ylabel('\Delta_t [C$/kWh]'); title('(a) price adder','FontWeight','normal');
legend('TOU','Location','southeast');
nexttile; hold on;
plot(hours,P.k_0+P.k_1*base,'-','Color',c_orig,'LineWidth',1.6);
plot(hours,P.k_0+delta_tou+P.k_1*base,'--','Color',c_tou,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Price [C$/kWh]'); title('(b) marginal price at the base load','FontWeight','normal');
legend('Original','TOU','Location','southeast');
save_fig(f,out,'ext_price_profiles');

%% price: total load
s0=find_scen(R,'Original price','M0 (none)','strict');
s1=find_scen(R,'TOU tariff','M0 (none)','strict');
s2=find_scen(R,'RTP tariff','M0 (none)','strict');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).global.z,'-','Color',c_orig,'LineWidth',1.6);
plot(hours,R(s1).global.z,'--','Color',c_tou,'LineWidth',1.6);
plot(hours,R(s2).global.z,'-.','Color',c_rtp,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
ylabel('Total load [kW]'); title('(a) total load','FontWeight','normal');
legend('Base load','Original','TOU','RTP','Location','southeast');
nexttile; hold on;
plot(hours,R(s0).global.z-base,'-','Color',c_orig,'LineWidth',1.6);
plot(hours,R(s1).global.z-base,'--','Color',c_tou,'LineWidth',1.6);
plot(hours,R(s2).global.z-base,'-.','Color',c_rtp,'LineWidth',1.6);
yline(0,'Color',[0.5 0.5 0.5]);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('EV charging load [kW]'); title('(b) EV charging load','FontWeight','normal');
legend('Original','TOU','RTP','Location','southeast');
save_fig(f,out,'ext_price_loads');

%% price: costs
names={'Original','TOU','RTP'};
Jpi=zeros(3,3); J0=zeros(3,3); peak=zeros(3,3);
slist={s0,s1,s2};
for i=1:3
    s=slist{i};
    Jpi(i,:)=[R(s).metrics_global.Jpi R(s).metrics_local.Jpi R(s).metrics_equal.Jpi];
    J0(i,:) =[R(s).metrics_global.J0  R(s).metrics_local.J0  R(s).metrics_equal.J0];
    peak(i,:)=[R(s).metrics_global.peak R(s).metrics_local.peak R(s).metrics_equal.peak];
end
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 10]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile;
b=bar(1:3,Jpi,'grouped'); grid on; xticks(1:3); xticklabels(names);
ylabel('Cost under own tariff [C$]'); title('(a) objective that is minimised','FontWeight','normal');
legend('Global','Local','Equal','Location','northwest');
nexttile;
b=bar(1:3,J0,'grouped'); grid on; xticks(1:3); xticklabels(names);
ylabel('Cost under original price [C$]'); title('(b) same schedules, original price','FontWeight','normal');
legend('Global','Local','Equal','Location','northwest');
save_fig(f,out,'ext_price_costs');

%% min level: cost and peak
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};
mean_min=zeros(1,5); Cg=zeros(1,5); Cl=zeros(1,5); Ce=zeros(1,5);
Pg=zeros(1,5); Pl=zeros(1,5); Pe=zeros(1,5); Dg=zeros(1,5); Dl=zeros(1,5);
for i=1:5
    s=find_scen(R,'Original price',mins{i},'strict');
    mean_min(i)=R(s).mean_E_min;
    Cg(i)=R(s).metrics_global.J0; Cl(i)=R(s).metrics_local.J0; Ce(i)=R(s).metrics_equal.J0;
    Pg(i)=R(s).metrics_global.peak; Pl(i)=R(s).metrics_local.peak; Pe(i)=R(s).metrics_equal.peak;
    Dg(i)=R(s).metrics_global.discharged; Dl(i)=R(s).metrics_local.discharged;
end
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(mean_min,Cg,'-o','Color',c_orig,'MarkerFaceColor',c_orig,'LineWidth',1.5);
plot(mean_min,Cl,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.5);
plot(mean_min,Ce,':^','Color',c_eq,'MarkerFaceColor',c_eq,'LineWidth',1.5);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Total cost [C$]'); title('(a) cost','FontWeight','normal');
legend('Global','Local','Equal','Location','northwest');
nexttile; hold on;
plot(mean_min,Pg,'-o','Color',c_orig,'MarkerFaceColor',c_orig,'LineWidth',1.5);
plot(mean_min,Pl,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.5);
plot(mean_min,Pe,':^','Color',c_eq,'MarkerFaceColor',c_eq,'LineWidth',1.5);
yline(max(base),'-.','Color',c_base,'LineWidth',1.4);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Peak load [kW]'); title('(b) peak','FontWeight','normal');
legend('Global','Local','Equal','Base load','Location','northwest');
save_fig(f,out,'ext_min_cost_peak');


%% min level: discharged energy
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
plot(mean_min,Dg,'-o','Color',c_orig,'MarkerFaceColor',c_orig,'LineWidth',1.5);
plot(mean_min,Dl,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.5);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Discharged energy [kWh]');
legend('Global','Local','Location','northeast');
save_fig(f,out,'ext_min_discharged');

%% min level: load profiles
s0=find_scen(R,'Original price','M0 (none)','strict');
s2=find_scen(R,'Original price','M2 (medium)','strict');
s4=find_scen(R,'Original price','M4 (very high)','strict');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 8]);
hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).global.z,'-','Color',[0 0 0],'LineWidth',1.5);
plot(hours,R(s2).global.z,'--','Color',[0.20 0.45 0.75],'LineWidth',1.5);
plot(hours,R(s4).global.z,'-.','Color',[0.80 0.15 0.10],'LineWidth',1.5);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Total load [kW]');
legend('Base load','E^{min}=0','E^{min} medium','E^{min} very high','Location','southeast');
save_fig(f,out,'ext_min_profiles');

%% min level: example EV
% pick the EV that goes furthest below the high minimum without a floor
sM4=find_scen(R,'Original price','M4 (very high)','strict');
Emin4=R(sM4).E_min;
origE=R(s0).global.Energy_variation(:,2:end);
gap=max(R(sM4).global.floor_E-origE,[],2);
[~,ev]=max(gap);
en0=R(s0).global.Energy_variation(ev,:);
en4=R(sM4).global.Energy_variation(ev,:);
fl4=R(sM4).global.floor_E(ev,:);
p0=R(s0).global.x_Matrix(ev,:);
p4=R(sM4).global.x_Matrix(ev,:);
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(0:24,en0,'-','Color',c_orig,'LineWidth',1.6);
plot(0:24,en4,'--','Color',c_rtp,'LineWidth',1.6);
stairs(1:24,fl4,'-.','Color',c_soft,'LineWidth',1.2);
grid on; xlim([0 24]); xticks(0:3:24);
ylabel('Energy [kWh]'); title(sprintf('(a) EV %d: arrival %.1f kWh, E^{min} %.1f kWh',ev,E0(ev),Emin4(ev)),'FontWeight','normal');
legend('Original','Minimum level','Floor','Location','southeast');
nexttile;
b=bar(hours,[p0' p4'],'grouped'); b(1).FaceColor=c_orig; b(2).FaceColor=c_rtp;
grid on; xlim([0.5 24.5]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Charging power [kW]'); title('(b) charging/discharging power','FontWeight','normal');
legend('Original','Minimum level','Location','northeast');
save_fig(f,out,'ext_min_example_ev');

%% arrival vs minimum
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
scatter(E0,Emin4,18,c_rtp,'filled');
plot([0 16],[0 16],'k--','LineWidth',1.2);
grid on; xlim([0 16]); ylim([0 14]);
xlabel('Arrival energy E_0 [kWh]'); ylabel('Minimum E^{min} [kWh]');
legend(sprintf('EVs (%.0f%% below minimum)',100*mean(E0<Emin4)),'E^{min}=E_0','Location','southeast');
save_fig(f,out,'ext_min_arrivals');

%% soft vs strict
sS2=find_scen(R,'Original price','M2 (medium)','soft');
sS4=find_scen(R,'Original price','M4 (very high)','soft');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.4);
plot(hours,R(s2).global.z,'-','Color',[0.20 0.45 0.75],'LineWidth',1.6);
plot(hours,R(sS2).global.z,'--','Color',c_soft,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
ylabel('Total load [kW]'); title('(a) medium minimum','FontWeight','normal');
legend('Base load','Strict','Soft','Location','southeast');
nexttile; hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.4);
plot(hours,R(s4).global.z,'-','Color',[0.80 0.15 0.10],'LineWidth',1.6);
plot(hours,R(sS4).global.z,'--','Color',c_soft,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Total load [kW]'); title('(b) very high minimum','FontWeight','normal');
legend('Base load','Strict','Soft','Location','southeast');
save_fig(f,out,'ext_min_soft_strict');

%% combined
sR4=find_scen(R,'RTP tariff','M4 (very high)','strict');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 8]);
hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).global.z,'-','Color',c_orig,'LineWidth',1.5);
plot(hours,R(s2).global.z,'--','Color',c_rtp,'LineWidth',1.5);
plot(hours,R(sR4).global.z,'-.','Color',c_tou,'LineWidth',1.8);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Total load [kW]');
legend('Base load','Original','Minimum level only','Price + minimum','Location','southeast');
save_fig(f,out,'ext_combined');

%% price scaling (A3)
alpha=[0.5 0.75 1 1.25 1.5 2];
base_cost=[237.2558 240.6024 261.8818];  % global, local, equal
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
plot(alpha,alpha*base_cost(1),'-o','Color',c_orig,'MarkerFaceColor',c_orig,'LineWidth',1.5);
plot(alpha,alpha*base_cost(2),'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.5);
plot(alpha,alpha*base_cost(3),':^','Color',c_eq,'MarkerFaceColor',c_eq,'LineWidth',1.5);
grid on; xlabel('Uniform price factor \alpha'); ylabel('Total cost [C$]');
legend('Global','Local','Equal','Location','northwest');
save_fig(f,out,'sens_price_scale');

fprintf('Extension figures written to %s\n',out);

%========================================================================
%% make_extension_tables
%========================================================================
clearvars -except root; close all;

out=fullfile(root,'paper_review','tables');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

prices={'Original price','TOU tariff','RTP tariff'};
plabels={'Original','TOU','RTP'};
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};

% price (no minimum level)
fid=fopen(fullfile(out,'price_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{llcccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Price} & \\textbf{Scheme} & \\textbf{Optimized cost} & \\textbf{Original cost} & \\textbf{Peak} & \\textbf{Discharged} \\\\\n');
fprintf(fid,'            & & [C\\$] & [C\\$] & [kW] & [kWh] \\\\\n            \\midrule\n');
for ip=1:3
    s=find_scen(R,prices{ip},'M0 (none)','strict');
    mg=R(s).metrics_global; ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'            %-8s & Global & %.2f & %.2f & %.1f & %.1f \\\\\n',plabels{ip},mg.Jpi,mg.J0,mg.peak,mg.discharged);
    fprintf(fid,'                     & Local  & %.2f & %.2f & %.1f & %.1f \\\\\n',ml.Jpi,ml.J0,ml.peak,ml.discharged);
    fprintf(fid,'                     & Equal  & %.2f & %.2f & %.1f & %.1f \\\\\n',me.Jpi,me.J0,me.peak,me.discharged);
    if ip<3, fprintf(fid,'            \\midrule\n'); end
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Price extension without a minimum battery level. Optimized cost is the objective under the tariff that is minimised; original cost is the same schedule evaluated with the original price.}\\label{tab:price_results}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% minimum level
fid=fopen(fullfile(out,'min_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n    \\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'        \\begin{tabular}{lcccccccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Scenario} & \\textbf{Mean $E^{\\min}$} & \\textbf{Below} & \\multicolumn{3}{c}{\\textbf{Cost}} & \\multicolumn{2}{c}{\\textbf{Peak}} & \\textbf{Equal} \\\\\n');
fprintf(fid,'            & & \\textbf{min.} & Global & Local & Equal & Global & Local & \\textbf{viol.} \\\\\n');
fprintf(fid,'            & [kWh] & & [C\\$] & [C\\$] & [C\\$] & [kW] & [kW] & \\\\\n            \\midrule\n');
for im=1:5
    s=find_scen(R,'Original price',mins{im},'strict');
    mg=R(s).metrics_global; ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'            %-14s & %-5.2f & %-3d & %.2f & %.2f & %.2f & %.1f & %.1f & %d \\\\\n', ...
        mins{im},R(s).mean_E_min,R(s).n_below_min,mg.J0,ml.J0,me.J0,mg.peak,ml.peak,me.violations);
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Minimum battery level with the original price. ``Below min.'''' is the number of EVs arriving with $E^0_m<E^{\\min}_m$; ``Equal viol.'''' is the number of EV-interval pairs in which the equal-allocation heuristic violates the strict floor.}\\label{tab:min_results}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% combined
fid=fopen(fullfile(out,'combined_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{llcccccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Price} & \\textbf{Minimum} & \\multicolumn{2}{c}{\\textbf{Global cost}} & \\multicolumn{2}{c}{\\textbf{Local cost}} & \\multicolumn{2}{c}{\\textbf{Peak}} \\\\\n');
fprintf(fid,'            & & Optimized & Original & Optimized & Original & Global & Local \\\\\n');
fprintf(fid,'            & & [C\\$] & [C\\$] & [C\\$] & [C\\$] & [kW] & [kW] \\\\\n            \\midrule\n');
for ip=[2 3]
    for im=[1 3 5]
        s=find_scen(R,prices{ip},mins{im},'strict');
        mg=R(s).metrics_global; ml=R(s).metrics_local;
        fprintf(fid,'            %s & %-14s & %.2f & %.2f & %.2f & %.2f & %.1f & %.1f \\\\\n', ...
            plabels{ip},mins{im},mg.Jpi,mg.J0,ml.Jpi,ml.J0,mg.peak,ml.peak);
    end
    if ip==2, fprintf(fid,'            \\midrule\n'); end
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Combined price and minimum-level scenarios.}\\label{tab:combined_results}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% soft vs strict
fid=fopen(fullfile(out,'soft_strict_results.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{llcccccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Minimum} & \\textbf{Floor} & \\multicolumn{3}{c}{\\textbf{Cost}} & \\multicolumn{2}{c}{\\textbf{Peak}} & \\textbf{Equal} \\\\\n');
fprintf(fid,'            & & Global & Local & Equal & Global & Local & \\textbf{viol.} \\\\\n');
fprintf(fid,'            & & [C\\$] & [C\\$] & [C\\$] & [kW] & [kW] & \\\\\n            \\midrule\n');
for im=[3 5]
    for fl={'strict','soft'}
        s=find_scen(R,'Original price',mins{im},fl{1});
        mg=R(s).metrics_global; ml=R(s).metrics_local; me=R(s).metrics_equal;
        fprintf(fid,'            %s & %s & %.2f & %.2f & %.2f & %.1f & %.1f & %d \\\\\n', ...
            mins{im},fl{1},mg.J0,ml.J0,me.J0,mg.peak,ml.peak,me.violations);
    end
    if im==3, fprintf(fid,'            \\midrule\n'); end
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Soft arrival-level floor versus strict time-dependent floor.}\\label{tab:soft_strict}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% price scaling
fid=fopen(fullfile(out,'price_scale.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{lccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Price factor $\\alpha$} & \\textbf{Global} & \\textbf{Local} & \\textbf{Equal} \\\\\n');
fprintf(fid,'            & [C\\$] & [C\\$] & [C\\$] \\\\\n            \\midrule\n');
alpha=[0.5 0.75 1 1.25 1.5 2];
cost=[237.2558 240.6024 261.8818];
for i=1:numel(alpha)
    fprintf(fid,'            %.2f & %.2f & %.2f & %.2f \\\\\n',alpha(i),alpha(i)*cost(1),alpha(i)*cost(2),alpha(i)*cost(3));
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Uniform scaling of all electricity prices. The objective scales by $\\alpha$ and the optimal schedule is unchanged.}\\label{tab:price_scale}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

fprintf('Tables written to %s\n',out);

%========================================================================
%% make_local_only_figures
%========================================================================
clearvars -except root; close all;

out  = fullfile(root,'paper_review','figures');
load(fullfile(root,'reproduce','extension_results.mat'));
hours = 1:P.num_slot;
base = L_b_mic(:);

c_base=[0.80 0.50 0.10];
c_loc =[0 0.30 0.85];

%% price: costs (original and TOU, RTP left out)
s0=find_scen(R,'Original price','M0 (none)','strict');
s1=find_scen(R,'TOU tariff','M0 (none)','strict');
names={'Original','TOU'};
Jpi=zeros(2,1); J0=zeros(2,1);
slist={s0,s1};
for i=1:2
    Jpi(i)=R(slist{i}).metrics_local.Jpi;
    J0(i) =R(slist{i}).metrics_local.J0;
end
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 10]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile;
b=bar(1:2,Jpi,0.55); b.FaceColor=c_loc; grid on; xticks(1:2); xticklabels(names);
ylabel('Cost under own tariff [C$]'); title('(a) objective that is minimised','FontWeight','normal');
nexttile;
b=bar(1:2,J0,0.55); b.FaceColor=c_loc; grid on; xticks(1:2); xticklabels(names);
ylabel('Cost under original price [C$]'); title('(b) same schedules, original price','FontWeight','normal');
save_fig(f,out,'local_price_costs');

%% price: total load and EV load (original and TOU)
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).local.z,'-','Color',[0 0 0],'LineWidth',1.6);
plot(hours,R(s1).local.z,'--','Color',c_loc,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
ylabel('Total load [kW]'); title('(a) total load','FontWeight','normal');
legend('Base load','Original','TOU','Location','southeast');
nexttile; hold on;
plot(hours,R(s0).local.z-base,'-','Color',[0 0 0],'LineWidth',1.6);
plot(hours,R(s1).local.z-base,'--','Color',c_loc,'LineWidth',1.6);
yline(0,'Color',[0.5 0.5 0.5]);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('EV charging load [kW]'); title('(b) EV charging load','FontWeight','normal');
legend('Original','TOU','Location','southeast');
save_fig(f,out,'local_price_loads');

%% minimum level: cost and peak
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};
mean_min=zeros(1,5); C=zeros(1,5); Pk=zeros(1,5); D=zeros(1,5);
for i=1:5
    s=find_scen(R,'Original price',mins{i},'strict');
    mean_min(i)=R(s).mean_E_min;
    C(i)=R(s).metrics_local.J0;
    Pk(i)=R(s).metrics_local.peak;
    D(i)=R(s).metrics_local.discharged;
end
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(mean_min,C,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.6);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Total cost [C$]'); title('(a) cost','FontWeight','normal');
nexttile; hold on;
plot(mean_min,Pk,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.6);
yline(max(base),'-.','Color',c_base,'LineWidth',1.4);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Peak load [kW]'); title('(b) peak','FontWeight','normal');
legend('Local','Base load','Location','northwest');
save_fig(f,out,'local_min_cost_peak');

%% minimum level: discharged energy
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
plot(mean_min,D,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.6);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Discharged energy [kWh]');
save_fig(f,out,'local_min_discharged');

%% combined: TOU with and without the very high minimum
sT4=find_scen(R,'TOU tariff','M4 (very high)','strict');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 8]);
hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).local.z,'-','Color',[0 0 0],'LineWidth',1.5);
plot(hours,R(s1).local.z,'--','Color',c_loc,'LineWidth',1.5);
plot(hours,R(sT4).local.z,'-.','Color',[0.80 0.15 0.10],'LineWidth',1.8);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Total load [kW]');
legend('Base load','Original','TOU, no minimum','TOU, very high minimum','Location','southeast');
save_fig(f,out,'local_combined');

fprintf('Local-only figures written to %s\n',out);

%========================================================================
%% make_local_only_tables
%========================================================================
clearvars -except root; close all;

out=fullfile(root,'paper_review','tables','local_only');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

% RTP is left out of the local-only report
prices={'Original price','TOU tariff'};
plabels={'Original','TOU'};
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};

% price only
fid=fopen(fullfile(out,'price_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{lcccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Price} & \\textbf{Optimized cost} & \\textbf{Original cost} & \\textbf{Peak} & \\textbf{Discharged} \\\\\n');
fprintf(fid,'            & [C\\$] & [C\\$] & [kW] & [kWh] \\\\\n            \\midrule\n');
for ip=1:2
    s=find_scen(R,prices{ip},'M0 (none)','strict'); ml=R(s).metrics_local;
    fprintf(fid,'            %s & %.2f & %.2f & %.1f & %.1f \\\\\n',plabels{ip},ml.Jpi,ml.J0,ml.peak,ml.discharged);
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Local-scheme results for the two price cases without a minimum level. Optimized cost is the objective under the tariff that is minimised; original cost is the same schedule evaluated with the original price.}\\label{tab:price_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% minimum level
fid=fopen(fullfile(out,'min_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n    \\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'        \\begin{tabular}{lccccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Scenario} & \\textbf{Mean $E^{\\min}$} & \\textbf{Below} & \\textbf{Cost} & \\textbf{Peak} & \\textbf{Disch.} \\\\\n');
fprintf(fid,'            & [kWh] & & [C\\$] & [kW] & [kWh] \\\\\n            \\midrule\n');
for im=1:5
    s=find_scen(R,'Original price',mins{im},'strict'); ml=R(s).metrics_local;
    fprintf(fid,'            %-14s & %-5.2f & %-3d & %.2f & %.1f & %.1f \\\\\n', ...
        mins{im},R(s).mean_E_min,R(s).n_below_min,ml.J0,ml.peak,ml.discharged);
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Local-scheme results for the minimum battery level with the original price. Below column is the number of EVs arriving with $E^{\\text{ini}}_m<E^{\\min}_m$.}\\label{tab:min_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% combined (TOU only)
fid=fopen(fullfile(out,'combined_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{llccc}\n        \\toprule\n');
fprintf(fid,'        \\textbf{Price} & \\textbf{Minimum} & \\textbf{Optimized cost} & \\textbf{Original cost} & \\textbf{Peak} \\\\\n');
fprintf(fid,'        & & [C\\$] & [C\\$] & [kW] \\\\\n        \\midrule\n');
for im=[1 3 5]
    s=find_scen(R,prices{2},mins{im},'strict'); ml=R(s).metrics_local;
    fprintf(fid,'        %s & %-14s & %.2f & %.2f & %.1f \\\\\n', ...
        plabels{2},mins{im},ml.Jpi,ml.J0,ml.peak);
end
fprintf(fid,'        \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Combined price and minimum-level scenarios for the local scheme.}\\label{tab:combined_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% soft vs strict
fid=fopen(fullfile(out,'soft_strict_local.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{llcc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Minimum} & \\textbf{Floor} & \\textbf{Cost} & \\textbf{Peak} \\\\\n');
fprintf(fid,'            & & [C\\$] & [kW] \\\\\n            \\midrule\n');
for im=[3 5]
    for fl={'strict','soft'}
        s=find_scen(R,'Original price',mins{im},fl{1}); ml=R(s).metrics_local;
        fprintf(fid,'            %s & %s & %.2f & %.1f \\\\\n',mins{im},fl{1},ml.J0,ml.peak);
    end
    if im==3, fprintf(fid,'            \\midrule\n'); end
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Soft arrival-level floor versus strict time-dependent floor for the local scheme.}\\label{tab:soft_strict_local}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

fprintf('Local-only tables written to %s\n',out);

%========================================================================
%% make_without_global_figures
%========================================================================
clearvars -except root; close all;

out  = fullfile(root,'paper_review','figures');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

hours = 1:P.num_slot;
E0 = EV_info(:,3);
base = L_b_mic(:);

c_base=[0.80 0.50 0.10];
c_orig=[0 0 0];
c_tou =[0 0.30 0.85];
c_rtp =[0.85 0.20 0.10];
c_loc =[0 0.30 0.85];
c_eq  =[0.20 0.65 0.20];
c_soft=[0.55 0.20 0.65];

%% price profiles (no scheme)
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 10]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(hours,delta_tou,'-o','Color',c_tou,'MarkerFaceColor',c_tou,'LineWidth',1.4);
plot(hours,delta_rtp,'-s','Color',c_rtp,'MarkerFaceColor',c_rtp,'LineWidth',1.4);
yline(0,'Color',[0.5 0.5 0.5]);
grid on; xlim([1 24]); xticks(0:3:24);
ylabel('\Delta_t [C$/kWh]'); title('(a) price adder','FontWeight','normal');
legend('TOU','RTP','Location','southeast');
nexttile; hold on;
plot(hours,P.k_0+P.k_1*base,'-','Color',c_orig,'LineWidth',1.6);
plot(hours,P.k_0+delta_tou+P.k_1*base,'--','Color',c_tou,'LineWidth',1.6);
plot(hours,P.k_0+delta_rtp+P.k_1*base,'-.','Color',c_rtp,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Price [C$/kWh]'); title('(b) marginal price at the base load','FontWeight','normal');
legend('Original','TOU','RTP','Location','southeast');
save_fig(f,out,'noglobal_price_profiles');

%% price: local total load and local EV charging load
s0=find_scen(R,'Original price','M0 (none)','strict');
s1=find_scen(R,'TOU tariff','M0 (none)','strict');
s2=find_scen(R,'RTP tariff','M0 (none)','strict');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).local.z,'-','Color',c_orig,'LineWidth',1.6);
plot(hours,R(s1).local.z,'--','Color',c_tou,'LineWidth',1.6);
plot(hours,R(s2).local.z,'-.','Color',c_rtp,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
ylabel('Total load [kW]'); title('(a) total load','FontWeight','normal');
legend('Base load','Local, original','Local, TOU','Local, RTP','Location','southeast');
nexttile; hold on;
plot(hours,R(s0).local.z-base,'-','Color',c_orig,'LineWidth',1.6);
plot(hours,R(s1).local.z-base,'--','Color',c_tou,'LineWidth',1.6);
plot(hours,R(s2).local.z-base,'-.','Color',c_rtp,'LineWidth',1.6);
yline(0,'Color',[0.5 0.5 0.5]);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('EV charging load [kW]'); title('(b) EV charging load','FontWeight','normal');
legend('Original','TOU','RTP','Location','southeast');
save_fig(f,out,'noglobal_price_loads');

%% price: costs for local and equal
names={'Original','TOU','RTP'};
Jpi=zeros(3,2); J0=zeros(3,2);
slist={s0,s1,s2};
for i=1:3
    s=slist{i};
    Jpi(i,:)=[R(s).metrics_local.Jpi R(s).metrics_equal.Jpi];
    J0(i,:) =[R(s).metrics_local.J0  R(s).metrics_equal.J0];
end
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 10]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile;
bar(1:3,Jpi,'grouped'); grid on; xticks(1:3); xticklabels(names);
ylabel('Cost under own tariff [C$]'); title('(a) objective that is minimised','FontWeight','normal');
legend('Local','Equal allocation','Location','northwest');
nexttile;
bar(1:3,J0,'grouped'); grid on; xticks(1:3); xticklabels(names);
ylabel('Cost under original price [C$]'); title('(b) same schedules, original price','FontWeight','normal');
legend('Local','Equal allocation','Location','northwest');
save_fig(f,out,'noglobal_price_costs');

%% minimum level: local and equal cost/peak
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};
mean_min=zeros(1,5); Cl=zeros(1,5); Ce=zeros(1,5);
Pl=zeros(1,5); Pe=zeros(1,5); Dl=zeros(1,5); De=zeros(1,5);
for i=1:5
    s=find_scen(R,'Original price',mins{i},'strict');
    mean_min(i)=R(s).mean_E_min;
    Cl(i)=R(s).metrics_local.J0; Ce(i)=R(s).metrics_equal.J0;
    Pl(i)=R(s).metrics_local.peak; Pe(i)=R(s).metrics_equal.peak;
    Dl(i)=R(s).metrics_local.discharged; De(i)=R(s).metrics_equal.discharged;
end
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(mean_min,Cl,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.6);
plot(mean_min,Ce,':^','Color',c_eq,'MarkerFaceColor',c_eq,'LineWidth',1.6);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Total cost [C$]'); title('(a) cost','FontWeight','normal');
legend('Local','Equal allocation','Location','northwest');
nexttile; hold on;
plot(mean_min,Pl,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.6);
plot(mean_min,Pe,':^','Color',c_eq,'MarkerFaceColor',c_eq,'LineWidth',1.6);
yline(max(base),'-.','Color',c_base,'LineWidth',1.4);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Peak load [kW]'); title('(b) peak','FontWeight','normal');
legend('Local','Equal allocation','Base load','Location','northwest');
save_fig(f,out,'noglobal_min_cost_peak');

%% minimum level: local load profiles
s0=find_scen(R,'Original price','M0 (none)','strict');
s2=find_scen(R,'Original price','M2 (medium)','strict');
s4=find_scen(R,'Original price','M4 (very high)','strict');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 8]);
hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).local.z,'-','Color',[0 0 0],'LineWidth',1.5);
plot(hours,R(s2).local.z,'--','Color',[0.20 0.45 0.75],'LineWidth',1.5);
plot(hours,R(s4).local.z,'-.','Color',[0.80 0.15 0.10],'LineWidth',1.5);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Total load [kW]');
legend('Base load','E^{min}=0','E^{min} medium','E^{min} very high','Location','southeast');
save_fig(f,out,'noglobal_min_profiles');

%% minimum level: local discharged energy
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
plot(mean_min,Dl,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.6);
plot(mean_min,De,':^','Color',c_eq,'MarkerFaceColor',c_eq,'LineWidth',1.6);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Discharged energy [kWh]');
legend('Local','Equal allocation','Location','northeast');
save_fig(f,out,'noglobal_min_discharged');

%% example EV: local original vs local strict
Emin4=R(s4).E_min;
origE=R(s0).local.Energy_variation(:,2:end);
gap=max(R(s4).global.floor_E-origE,[],2);
[~,ev]=max(gap);
en0=R(s0).local.Energy_variation(ev,:);
en4=R(s4).local.Energy_variation(ev,:);
fl4=R(s4).global.floor_E(ev,:);
p0=R(s0).local.x_Matrix(ev,:);
p4=R(s4).local.x_Matrix(ev,:);
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(0:24,en0,'-','Color',c_orig,'LineWidth',1.6);
plot(0:24,en4,'--','Color',c_rtp,'LineWidth',1.6);
stairs(1:24,fl4,'-.','Color',c_soft,'LineWidth',1.2);
grid on; xlim([0 24]); xticks(0:3:24);
ylabel('Energy [kWh]'); title(sprintf('(a) EV %d: arrival %.1f kWh, E^{min} %.1f kWh',ev,E0(ev),Emin4(ev)),'FontWeight','normal');
legend('Local, original','Local, minimum','Floor','Location','southeast');
nexttile;
b=bar(hours,[p0' p4'],'grouped'); b(1).FaceColor=c_orig; b(2).FaceColor=c_rtp;
grid on; xlim([0.5 24.5]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Charging power [kW]'); title('(b) local charging/discharging power','FontWeight','normal');
legend('Original','Minimum','Location','northeast');
save_fig(f,out,'noglobal_min_example_ev');

%% arrival vs minimum (scheme independent)
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
scatter(E0,Emin4,18,c_rtp,'filled');
plot([0 16],[0 16],'k--','LineWidth',1.2);
grid on; xlim([0 16]); ylim([0 14]);
xlabel('Arrival energy E_0 [kWh]'); ylabel('Minimum E^{min} [kWh]');
legend(sprintf('EVs (%.0f%% below minimum)',100*mean(E0<Emin4)),'E^{min}=E_0','Location','southeast');
save_fig(f,out,'noglobal_min_arrivals');

%% soft vs strict: local profiles
sS2=find_scen(R,'Original price','M2 (medium)','soft');
sS4=find_scen(R,'Original price','M4 (very high)','soft');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 11]);
tiledlayout(2,1,'TileSpacing','compact','Padding','compact');
nexttile; hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.4);
plot(hours,R(s2).local.z,'-','Color',[0.20 0.45 0.75],'LineWidth',1.6);
plot(hours,R(sS2).local.z,'--','Color',c_soft,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
ylabel('Total load [kW]'); title('(a) medium minimum','FontWeight','normal');
legend('Base load','Strict','Soft','Location','southeast');
nexttile; hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.4);
plot(hours,R(s4).local.z,'-','Color',[0.80 0.15 0.10],'LineWidth',1.6);
plot(hours,R(sS4).local.z,'--','Color',c_soft,'LineWidth',1.6);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Total load [kW]'); title('(b) very high minimum','FontWeight','normal');
legend('Base load','Strict','Soft','Location','southeast');
save_fig(f,out,'noglobal_min_soft_strict');

%% combined: local
sR4=find_scen(R,'RTP tariff','M4 (very high)','strict');
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 8]);
hold on;
plot(hours,base,'-.','Color',c_base,'LineWidth',1.5);
plot(hours,R(s0).local.z,'-','Color',c_orig,'LineWidth',1.5);
plot(hours,R(s2).local.z,'--','Color',c_rtp,'LineWidth',1.5);
plot(hours,R(sR4).local.z,'-.','Color',c_tou,'LineWidth',1.8);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Total load [kW]');
legend('Base load','Local, original','Local, minimum only','Local, price + minimum','Location','southeast');
save_fig(f,out,'noglobal_combined');

fprintf('No-global figures written to %s\n',out);

%========================================================================
%% make_without_global_tables
%========================================================================
clearvars -except root; close all;

out=fullfile(root,'paper_review','tables','without_global');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

prices={'Original price','TOU tariff','RTP tariff'};
plabels={'Original','TOU','RTP'};
mins={'M0 (none)','M1 (low)','M2 (medium)','M3 (high)','M4 (very high)'};

% ---------------------------------------------------------------- price only
fid=fopen(fullfile(out,'price_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n');
fprintf(fid,'        \\begin{tabular}{llcccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Price} & \\textbf{Scheme} & \\textbf{Optimized cost} & \\textbf{Original cost} & \\textbf{Peak} & \\textbf{Discharged} \\\\\n');
fprintf(fid,'            & & [C\\$] & [C\\$] & [kW] & [kWh] \\\\\n            \\midrule\n');
for ip=1:3
    s=find_scen(R,prices{ip},'M0 (none)','strict');
    ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'            %-8s & Local & %.2f & %.2f & %.1f & %.1f \\\\\n',plabels{ip},ml.Jpi,ml.J0,ml.peak,ml.discharged);
    fprintf(fid,'                     & Equal & %.2f & %.2f & %.1f & %.1f \\\\\n',me.Jpi,me.J0,me.peak,me.discharged);
    if ip<3, fprintf(fid,'            \\midrule\n'); end
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Price-only results without the global scheme. Optimized cost is the objective under the tariff that is minimised; original cost is the same schedule evaluated with the original price.}\\label{tab:price_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- minimum level
fid=fopen(fullfile(out,'min_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n    \\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'        \\begin{tabular}{lcccccccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Scenario} & \\textbf{Mean $E^{\\min}$} & \\textbf{Below} & \\multicolumn{2}{c}{\\textbf{Cost}} & \\multicolumn{2}{c}{\\textbf{Peak}} & \\textbf{Local} & \\textbf{Equal} \\\\\n');
fprintf(fid,'            & & \\textbf{min.} & Local & Equal & Local & Equal & \\textbf{disch.} & \\textbf{viol.} \\\\\n');
fprintf(fid,'            & [kWh] & & [C\\$] & [C\\$] & [kW] & [kW] & [kWh] & \\\\\n            \\midrule\n');
for im=1:5
    s=find_scen(R,'Original price',mins{im},'strict');
    ml=R(s).metrics_local; me=R(s).metrics_equal;
    fprintf(fid,'            %-14s & %-5.2f & %-3d & %.2f & %.2f & %.1f & %.1f & %.1f & %d \\\\\n', ...
        mins{im},R(s).mean_E_min,R(s).n_below_min,ml.J0,me.J0,ml.peak,me.peak,ml.discharged,me.violations);
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Minimum battery level with the original price, without the global scheme. ``Below min.'''' is the number of EVs arriving with $E^0_m<E^{\\min}_m$; the equal-allocation heuristic ignores the floor, so only its violation count changes.}\\label{tab:min_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- combined
fid=fopen(fullfile(out,'combined_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n    \\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'        \\begin{tabular}{llccccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Price} & \\textbf{Minimum} & \\multicolumn{3}{c}{\\textbf{Local}} & \\multicolumn{2}{c}{\\textbf{Equal}} \\\\\n');
fprintf(fid,'            & & Optimized cost & Original cost & Peak & Original cost & Peak \\\\\n');
fprintf(fid,'            & & [C\\$] & [C\\$] & [kW] & [C\\$] & [kW] \\\\\n            \\midrule\n');
for ip=[2 3]
    for im=[1 3 5]
        s=find_scen(R,prices{ip},mins{im},'strict');
        ml=R(s).metrics_local; me=R(s).metrics_equal;
        fprintf(fid,'            %s & %-14s & %.2f & %.2f & %.1f & %.2f & %.1f \\\\\n', ...
            plabels{ip},mins{im},ml.Jpi,ml.J0,ml.peak,me.J0,me.peak);
    end
    if ip==2, fprintf(fid,'            \\midrule\n'); end
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Combined price and minimum-level scenarios without the global scheme. The equal-allocation schedule does not react to the minimum level.}\\label{tab:combined_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

% ---------------------------------------------------------------- soft vs strict
fid=fopen(fullfile(out,'soft_strict_noglobal.tex'),'w');
fprintf(fid,'\\begin{table}[htbp]\n    \\centering\n    \\footnotesize\n    \\setlength{\\tabcolsep}{4pt}\n');
fprintf(fid,'        \\begin{tabular}{llccccc}\n            \\toprule\n');
fprintf(fid,'            \\textbf{Minimum} & \\textbf{Floor} & \\multicolumn{2}{c}{\\textbf{Cost}} & \\multicolumn{2}{c}{\\textbf{Peak}} & \\textbf{Equal} \\\\\n');
fprintf(fid,'            & & Local & Equal & Local & Equal & \\textbf{viol.} \\\\\n');
fprintf(fid,'            & & [C\\$] & [C\\$] & [kW] & [kW] & \\\\\n            \\midrule\n');
for im=[3 5]
    for fl={'strict','soft'}
        s=find_scen(R,'Original price',mins{im},fl{1});
        ml=R(s).metrics_local; me=R(s).metrics_equal;
        fprintf(fid,'            %s & %s & %.2f & %.2f & %.1f & %.1f & %d \\\\\n', ...
            mins{im},fl{1},ml.J0,me.J0,ml.peak,me.peak,me.violations);
    end
    if im==3, fprintf(fid,'            \\midrule\n'); end
end
fprintf(fid,'            \\bottomrule\n        \\end{tabular}\n');
fprintf(fid,'    \\caption{Soft arrival-level floor versus strict time-dependent floor without the global scheme.}\\label{tab:soft_strict_noglobal}\n');
fprintf(fid,'\\end{table}\n'); fclose(fid);

fprintf('No-global tables written to %s\n',out);

%% local functions

function save_fig(f,out,name)
    exportgraphics(f,fullfile(out,[name '.pdf']),'ContentType','vector');
end

function s = find_scen(R,price,minname,floor)
    s = find(strcmp({R.price_name},price) & strcmp({R.min_name},minname) ...
             & strcmp({R.floor_mode},floor),1);
    if isempty(s), error('Scenario not found: %s | %s | %s',price,minname,floor); end
end
