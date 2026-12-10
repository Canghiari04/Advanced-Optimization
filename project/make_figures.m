% Report figures for the reproduction (A2).
% Loads the workspace saved after running G_Main_cvx.m (reproduce/results.mat)
% and writes PDF files to paper_review/figures/.

root=fileparts(fileparts(mfilename('fullpath')));
R=load(fullfile(root,'reproduce','results.mat'));
out=fullfile(root,'paper_review','figures');
if ~exist(out,'dir'), mkdir(out); end

% one style per scheme, used on every figure (close to the paper)
c_base=[0.80 0.50 0.10];
c_glb=[0 0 0];
c_loc=[0 0.30 0.85];
c_eq=[0.20 0.65 0.20];
hours=1:R.num_slot;

% --- Fig. 4 equivalent: real vs forecasted base load
f=figure('Theme','light','Units','centimeters','Position',[2 2 14 6]);
plot(hours,R.L_b_mic,'-','Color','k','LineWidth',1.5); hold on;
plot(hours,R.P_L_b_mic,'--','Color',c_loc,'LineWidth',1.5);
grid on; xlim([1 24]); xticks(0:3:24);
xlabel('Time [h]'); ylabel('Load [kW]');
legend('Real base load','Forecasted base load','Location','southeast');
save_fig(f,out,'base_load');

% --- Fig. 5 equivalent: (a) charging load, (b) total load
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

% --- Fig. 6 equivalent: (a) energy and (b) charging power of EV 19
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

function save_fig(f,out,name)
    exportgraphics(f,fullfile(out,[name '.pdf']),'ContentType','vector');
end
