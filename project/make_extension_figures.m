% MAKE_EXTENSION_FIGURES  Figures and tables for the A3/A4/A5 report.
% Reads reproduce/extension_results.mat (written by run_extensions.m) and
% stores vector PDFs in paper_review/figures/.

root = fileparts(fileparts(mfilename('fullpath')));
out  = fullfile(root,'paper_review','figures');
if ~exist(out,'dir'), mkdir(out); end
load(fullfile(root,'reproduce','extension_results.mat'));

hours = 1:P.num_slot;
E0 = EV_info(:,3);
base = L_b_mic(:);

% consistent colours
c_base=[0.80 0.50 0.10];
c_orig=[0 0 0];
c_tou =[0 0.30 0.85];
c_rtp =[0.85 0.20 0.10];
c_loc =[0 0.30 0.85];
c_eq  =[0.20 0.65 0.20];
c_soft=[0.55 0.20 0.65];

%% ---------------------------------------------------------------- price profiles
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
save_fig(f,out,'ext_price_profiles');

%% ---------------------------------------------------------------- price: total load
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

%% ---------------------------------------------------------------- price: costs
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

%% ---------------------------------------------------------------- min level: cost and peak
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


%% ---------------------------------------------------------------- min level: discharged energy
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
plot(mean_min,Dg,'-o','Color',c_orig,'MarkerFaceColor',c_orig,'LineWidth',1.5);
plot(mean_min,Dl,'--s','Color',c_loc,'MarkerFaceColor',c_loc,'LineWidth',1.5);
grid on; xlabel('Mean E^{min} [kWh]'); ylabel('Discharged energy [kWh]');
legend('Global','Local','Location','northeast');
save_fig(f,out,'ext_min_discharged');

%% ---------------------------------------------------------------- min level: load profiles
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

%% ---------------------------------------------------------------- min level: example EV
% choose the EV whose original trajectory violates the high minimum most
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

%% ---------------------------------------------------------------- arrival vs minimum
f=figure('Theme','light','Units','centimeters','Position',[2 2 15 6]);
hold on;
scatter(E0,Emin4,18,c_rtp,'filled');
plot([0 16],[0 16],'k--','LineWidth',1.2);
grid on; xlim([0 16]); ylim([0 14]);
xlabel('Arrival energy E_0 [kWh]'); ylabel('Minimum E^{min} [kWh]');
legend(sprintf('EVs (%.0f%% below minimum)',100*mean(E0<Emin4)),'E^{min}=E_0','Location','southeast');
save_fig(f,out,'ext_min_arrivals');

%% ---------------------------------------------------------------- soft vs strict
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

%% ---------------------------------------------------------------- combined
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

%% ---------------------------------------------------------------- A3 price scaling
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

function s = find_scen(R,price,minname,floor)
    s = find(strcmp({R.price_name},price) & strcmp({R.min_name},minname) ...
             & strcmp({R.floor_mode},floor),1);
    if isempty(s), error('Scenario not found: %s | %s | %s',price,minname,floor); end
end

function save_fig(f,out,name)
    exportgraphics(f,fullfile(out,[name '.pdf']),'ContentType','vector');
end
