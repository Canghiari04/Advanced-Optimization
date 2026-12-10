% Report figures for the sensitivity study (A3): maximum charging power P_max.
% The numbers were obtained by changing P_max in G_Main_cvx.m (line 162),
% running it and copying the printed costs and peaks.
% Writes PDF files to paper_review/figures/.

root=fileparts(fileparts(mfilename('fullpath')));
out=fullfile(root,'paper_review','figures');

P_max_values=[3 3.7 5 7.4 11 22];  % 5 kW is the paper's value

% total cost [C$]: globally optimal, locally optimal, equal allocation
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

% total load of the locally optimal scheme, yy(:,3) in G_Main_cvx.m
L_loc_37=[1038.2 939.6 997.7 1047.4 1091.9 1102.5 1088.9 1183.8 1280.7 1336.4 1424.3 1516.6 ...
          1539.1 1497.1 1490.8 1465.3 1433.2 1419.7 1408.0 1493.3 1506.2 1505.9 1460.2 1295.2];
L_loc_5 =[1020.5 931.6 1002.6 1053.3 1099.9 1116.5 1116.2 1188.9 1280.2 1333.0 1424.5 1511.7 ...
          1535.4 1488.9 1481.4 1452.0 1419.8 1400.1 1379.6 1464.2 1481.5 1481.8 1540.8 1357.6];
L_loc_22=[975.3 939.8 1010.0 1060.7 1107.6 1128.1 1185.5 1200.8 1270.5 1318.1 1429.2 1510.7 ...
          1512.6 1470.4 1463.3 1433.4 1397.9 1374.7 1323.8 1400.1 1427.8 1413.1 1520.7 1687.8];

% base load, saved from G_Main_cvx.m (same as make_figures.m)
R=load(fullfile(root,'reproduce','results.mat'),'L_b_mic');
L_b=R.L_b_mic;

% same style per scheme as make_figures.m
c_base=[0.80 0.50 0.10];
c_s={[0 0 0],[0 0.30 0.85],[0.20 0.65 0.20]};
ls_s={'-o','--s',':^'};
names={'Globally optimal','Locally optimal','Equal allocation'};

% --- cost and peak vs P_max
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

% --- total load of the locally optimal scheme for some values of P_max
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

function save_fig(f,out,name)
    exportgraphics(f,fullfile(out,[name '.pdf']),'ContentType','vector');
end
