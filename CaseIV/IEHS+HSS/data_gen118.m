clc,clear
eloaddata = readmatrix('E:\项目\02 吉林国重\00 算例系统\Standard_case.xlsx', 'Sheet', 'EPS load-1 24');

%% mpc
ori_mpc = case118;
id_load = find(ori_mpc.bus(:,3)~=0);
id_gen = find(ori_mpc.bus(:,2)~=1);

N_branch = size(ori_mpc.branch,1);
N_gen = length(id_gen);
N_load = length(id_load);
N_bus = size(ori_mpc.bus,1);
id_nozero = unique([id_load;id_gen]);

%% load
for i = 1:length(eloaddata)
    ori_mpc.bus(eloaddata(1,i),3) = eloaddata(2,i)*50;
end

%% min max
Smax = ori_mpc.branch(:,6);
Smax = Smax+1000; % case118
Umax = ori_mpc.bus(:,12); 
Umin = ori_mpc.bus(:,13); 
Urate = 0.5*(Umax+Umin);
Pgmax = ori_mpc.gen(:,9);
Pgmin = ori_mpc.gen(:,10);
Qgmax = ori_mpc.gen(:,4);  % case118
Qgmin = ori_mpc.gen(:,5);  % case118
Sgmin = sqrt(Pgmin.^2+Qgmin.^2);
Sgmax = sqrt(Pgmax.^2+Qgmax.^2);
Sgrate = 0.5*(Sgmin+Sgmax);

%% 生成基准值
base_res=runopf(ori_mpc); %以最优潮流结果为基准值
Ubase=base_res.bus(:,8);
Slbase=sqrt(base_res.branch(:,14).^2+base_res.branch(:,15).^2);
Pgbase=base_res.gen(:,2); %发电机功率
Qgbase=base_res.gen(:,3);
Sgbase=sqrt(Pgbase.^2+Qgbase.^2); %发电机的视在
Pdbase=base_res.bus(:,3);%负荷功率
Qdbase=base_res.bus(:,4);
Sdbase=sqrt(Pdbase(id_load).^2+Qdbase(id_load).^2); %负荷的视在
Pbase=-Pdbase;%净注入
Qbase=-Qdbase;%净注入
Pbase(ori_mpc.gen(:,1))=Pbase(ori_mpc.gen(:,1))+Pgbase;
Qbase(ori_mpc.gen(:,1))=Qbase(ori_mpc.gen(:,1))+Qgbase;
Sbase=sqrt(Pbase.^2+Qbase.^2);


%% —————————————————— 生成数据 —————————————————— %%
mpc = ori_mpc;
N = 1;
% flag = ones(28*10*17*7*8,1);
flag = ones(10*17,1);
% for Pg10 = 0:10:270
    for Pg12 = 0:10:90
        for Pg25 = 0:10:160
            % for Pg46 = 0:10:60
            %     for Pg54 = 0:10:70
                    % mpc.gen(5,2) = Pg10;
                    mpc.gen(6,2) = Pg12;
                    mpc.gen(11,2) = Pg25;
                    % mpc.gen(20,2) = Pg46;
                    % mpc.gen(22,2) = Pg54;
    
                    %% 潮流结果
                    res = runpf(mpc);
                    new_U = res.bus(:,8);
                    new_Sl = sqrt(res.branch(:,14).^2+res.branch(:,15).^2);
                    new_Pg = res.gen(:,2); % 发电机功率
                    new_Qg = res.gen(:,3);
                    new_Sg = sqrt(new_Pg.^2+new_Qg.^2); % 发电机的视在
                    new_Pd = res.bus(:,3); % 负荷功率
                    new_Qd = res.bus(:,4);
                    new_Sd = sqrt(new_Pd(id_load).^2+new_Qd(id_load).^2); % 负荷的视在
                    new_P = -new_Pd; % 净注入
                    new_Q = -new_Qd; % 净注入
                    new_P(mpc.gen(:,1)) = new_P(mpc.gen(:,1))+new_Pg;
                    new_Q(mpc.gen(:,1)) = new_Q(mpc.gen(:,1))+new_Qg;
                    new_S = sqrt(new_P.^2+new_Q.^2);
    
                    %% 安全校验
                    if res.success
                        if sum(new_U>=Umin)==N_bus && sum(new_U<=Umax)==N_bus %全部在电压限内
                            if sum(new_Pg>=Pgmin)==N_gen && sum(new_Pg<=Pgmax)==N_gen %全部在发电机有功容量内
    %                           if sum(new_Qg>=Qgmin)==N_gen && sum(new_Qg<=Qgmax)==N_gen  %全部在发电机无功容量内
                                    if sum(new_Sl<=Smax)==N_branch % 线路未越限
                                        flag(N,1) = 0;
                                    end
    %                           end
                            end
                        end
                    end
    
                    Pd(N,:)=new_Pd';
                    Qd(N,:)=new_Qd';
                    Pg(N,:)=new_Pg';
                    Qg(N,:)=new_Qg';
                    N = N+1;
            %     end
            % end
        end
    end
% end

%% datasets
P = -Pd; Q = -Qd;
for i = 1:length(id_gen)
    P(:,id_gen(i)) = P(:,id_gen(i)) + Pg(:,i);
    Q(:,id_gen(i)) = Q(:,id_gen(i)) + Qg(:,i);
end

%% Fig
[id_sec] = find(flag == 0);
[id_unsec] = find(flag == 1);

figure(1);
plot(Pg(id_sec,6),Pg(id_sec,11),'.k');hold on;
plot(Pg(id_unsec,6),Pg(id_unsec,11),'.r');hold on;
xlabel('发电机12有功出力(MW)');
ylabel('发电机25有功出力(MW)');

figure(2);
Pgsec = [Pg(id_sec,6),Pg(id_sec,11)];
Pgunsec = [Pg(id_unsec,6),Pg(id_unsec,11)];
Pgsec_unique = unique(Pgsec, 'rows');
Pgunsec_unique = unique(Pgunsec, 'rows');
Pgdiff_sec_only = setdiff(Pgsec_unique, Pgunsec_unique, 'rows');
% 计算凸包
k = convhull(Pgdiff_sec_only(:,1), Pgdiff_sec_only(:,2));

% 绘制所有差集点12
figure;
hold on;

% 绘制凸包边界
plot(Pgdiff_sec_only(k,1), Pgdiff_sec_only(k,2), 'k-', 'LineWidth', 2);

% 填充凸包区域（可选）
fill(Pgdiff_sec_only(k,1), Pgdiff_sec_only(k,2), 'b', 'FaceAlpha', 0.2);

xlabel('Pg12(MW)');
ylabel('Pg25(MW)');
legend('Security Boundary', 'Security Region');
grid on;
hold off;














