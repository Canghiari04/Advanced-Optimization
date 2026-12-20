% MAKE_LOCAL_ONLY_FIGURES  Local-only versions of the cost/peak figures.
% Reads reproduce/extension_results.mat and writes paper_review/figures/local_*.pdf

root = fileparts(fileparts(mfilename('fullpath')));
out  = fullfile(root,'paper_review','figures');
load(fullfile(root,'reproduce','extension_results.mat'));
hours = 1:P.num_slot;
base = L_b_mic(:);

c_base=[0.80 0.50 0.10];
c_loc =[0 0.30 0.85];

%% price costs: local only (Original and TOU; RTP omitted from the figure)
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

%% price: local total load and local EV charging load (Original and TOU only)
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

%% minimum level: local cost and peak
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

%% minimum level: local discharged energy
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
plot(mean_min,D,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.6);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Discharged energy [kWh]');
save_fig(f,out,'local_min_discharged');

%% combined: local, TOU tariff with and without the very high minimum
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

function s = find_scen(R,price,minname,floor)
    s = find(strcmp({R.price_name},price) & strcmp({R.min_name},minname) ...
             & strcmp({R.floor_mode},floor),1);
    if isempty(s), error('Scenario not found: %s | %s | %s',price,minname,floor); end
end

function save_fig(f,out,name)
    exportgraphics(f,fullfile(out,[name '.pdf']),'ContentType','vector');
end
