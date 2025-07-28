clear;clc;close all;
global EPS_contingency_list t t_eps_contingency HS_contingency_list x_leak P_CHP2; %#ok<GVMIS>
fprintf(' ======================================== \n');
fprintf(' 1. Euler Implicit scheme\n 2. Central Implicit scheme\n 3. Method of characteristics scheme\n 4. First-order upwind scheme\n');
scheme = input('Selected Scheme:\n');
fprintf(' ======================================== \n');
EPS_contingency_list = 0; t_eps_contingency = 28801;
HS_contingency_list = 0; x_leak =0;
DHSdata;Init_data; 

%% CHP1
Phi_CHP1_0 = 43; Cm1 = 1.1;

for t = 1:N
    tic
    Phi_CHP1_err = 1;
    while Phi_CHP1_err > 1e-4
        %% HSS + DHS
        thermal_err = 1;
        while thermal_err>1e-3
            %% Numerical methods parameters
            v = Pipe_M(:,t+1)./s./rho;
            r = C*Pipe_M(:,t+1).*lamda;
            Kf = 0.0001*ones(npipes,1);

            switch scheme
                case 1
                    % EIS
                    EIS_miu1 = r.*v.*tau./(r.*h + r.*v.*tau + v.*h.*tau);
                    EIS_miu2 = r.*h./(r.*h + r.*v.*tau + v.*h.*tau);
                case 2
                    % CIS
                    CIS_miu1 = (2*r.*h + 2*r.*v.*tau - v.*h.*tau)./(2*r.*h + 2*r.*v.*tau + v.*h.*tau);
                    CIS_miu2 = (-2*r.*h + 2*r.*v.*tau - v.*h.*tau)./(2*r.*h + 2*r.*v.*tau + v.*h.*tau);
                    CIS_miu3 = (2*r.*h - 2*r.*v.*tau - v.*h.*tau)./(2*r.*h + 2*r.*v.*tau + v.*h.*tau);
                case 3
                    % MOC
                    MOC_miu = (2*C*Pipe_M(:,t).*lamda-h)./(2*C*Pipe_M(:,t).*lamda+h);
                case 4
                    % FUS
                    FUS_miu1 = tau.*Pipe_M(:,t)./rho./s./h;
                    FUS_miu2 = tau./(C.*rho.*s.*lamda);
            end

            %% fh
            %% fh1
            dfhs1 = cell(npipes,1);
            dfhr1 = cell(npipes,1);
            for k = 1:npipes
                dfhs1{k} = zeros(M(k),1);
                dfhr1{k} = zeros(M(k),1);
            end 
            for k = 1:npipes
                switch scheme
                    case 1
                        % EIS
                        for i = 1:M(k)
                            dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - EIS_miu1(k)*Pipe_Ts{k}(i,t+1) - EIS_miu2(k)*Pipe_Ts{k}(i+1,t);
                            dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - EIS_miu1(k)*Pipe_Tr{k}(i,t+1) - EIS_miu2(k)*Pipe_Tr{k}(i+1,t);
                        end
                    case 2
                        % CIS
                        for i = 1:M(k)
                            dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - CIS_miu1(k)*Pipe_Ts{k}(i,t) - CIS_miu2(k)*Pipe_Ts{k}(i,t+1) - CIS_miu3(k)*Pipe_Ts{k}(i+1,t);
                            dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - CIS_miu1(k)*Pipe_Tr{k}(i,t) - CIS_miu2(k)*Pipe_Tr{k}(i,t+1) - CIS_miu3(k)*Pipe_Tr{k}(i+1,t);
                        end
                    case 3
                        % MOC
                        for i = 1:M(k)
                            dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - MOC_miu(k)*Pipe_Ts{k}(i,t);
                            dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - MOC_miu(k)*Pipe_Tr{k}(i,t);
                        end
                    case 4
                        % FUS
                        for i = 1:M(k)
                            dfhs1{k}(i) = Pipe_Ts{k}(i+1,t+1) - Pipe_Ts{k}(i+1,t) + FUS_miu1(k)*(Pipe_Ts{k}(i+1,t) - Pipe_Ts{k}(i,t)) + FUS_miu2(k)*Pipe_Ts{k}(i+1,t);
                            dfhr1{k}(i) = Pipe_Tr{k}(i+1,t+1) - Pipe_Tr{k}(i+1,t) + FUS_miu1(k)*(Pipe_Tr{k}(i+1,t) - Pipe_Tr{k}(i,t)) + FUS_miu2(k)*Pipe_Tr{k}(i+1,t);
                        end
                end  
            end
            fhs1 = vertcat(dfhs1{:});
            fhr1 = vertcat(dfhr1{:});
            fh1 = [fhs1;fhr1];

            % Jfh1Ts Jfh1Tr
            Pipe_Jfhs1Ts = cell(npipes,1);
            Pipe_Jfhr1Tr = cell(npipes,1);
            for k = 1:npipes
                Pipe_Jfhs1Ts{k} = zeros(M(k),M(k)+1);
                Pipe_Jfhr1Tr{k} = zeros(M(k),M(k)+1);
            end

            for k = 1:npipes
                switch scheme
                    case 1
                        % EIS
                        for i = 1:M(k)
                            Pipe_Jfhs1Ts{k}(i,i) = - EIS_miu1(k); Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                            Pipe_Jfhr1Tr{k}(i,i) = - EIS_miu1(k); Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                        end
                    case 2
                        % CIS
                        for i = 1:M(k)
                            Pipe_Jfhs1Ts{k}(i,i) = - CIS_miu2(k); Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                            Pipe_Jfhr1Tr{k}(i,i) = - CIS_miu2(k); Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                        end
                    case 3
                        % MOC
                        for i = 1:M(k)
                            Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                            Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                        end
                    case 4
                        % FUS
                        for i = 1:M(k)
                            Pipe_Jfhs1Ts{k}(i,i+1) = 1;
                            Pipe_Jfhr1Tr{k}(i,i+1) = 1;
                        end
                end
            end
            Jfh1Ts = [blkdiag(Pipe_Jfhs1Ts{:}); zeros(N_piece,N_piece+npipes)];
            Jfh1Tr = [zeros(N_piece,N_piece+npipes); blkdiag(Pipe_Jfhr1Tr{:})];

            % Jfh1M
            Pipe_Jfhs1M = cell(npipes,1); Pipe_Jfhr1M = cell(npipes,1);
            for k = 1:npipes
                Pipe_Jfhs1M{k} = zeros(M(k),1);
                Pipe_Jfhr1M{k} = zeros(M(k),1);
            end
            for k = 1:npipes
                for i = 1:M(k)
                    switch scheme
                        case 1
                            % EIS
                            Pipe_Jfhs1M{k}(i) = tau/(rho*s(k)*h)*Pipe_Ts{k}(i+1,t+1) - tau/(rho*s(k)*h)*Pipe_Ts{k}(i,t+1);
                            Pipe_Jfhr1M{k}(i) = tau/(rho*s(k)*h)*Pipe_Tr{k}(i+1,t+1) - tau/(rho*s(k)*h)*Pipe_Tr{k}(i,t+1);
                        case 2
                            % CIS
                            Pipe_Jfhs1M{k}(i) = tau/(rho*s(k)*h)*Pipe_Ts{k}(i+1,t+1) - tau/(rho*s(k)*h)*Pipe_Ts{k}(i,t) - tau/(rho*s(k)*h)*Pipe_Ts{k}(i,t+1) + tau/(rho*s(k)*h)*Pipe_Ts{k}(i+1,t);
                            Pipe_Jfhr1M{k}(i) = tau/(rho*s(k)*h)*Pipe_Tr{k}(i+1,t+1) - tau/(rho*s(k)*h)*Pipe_Tr{k}(i,t) - tau/(rho*s(k)*h)*Pipe_Tr{k}(i,t+1) + tau/(rho*s(k)*h)*Pipe_Tr{k}(i+1,t);
                        case 3
                            % MOC
                            Pipe_Jfhs1M{k} = zeros(M(k),1);
                            Pipe_Jfhr1M{k} = zeros(M(k),1);
                        case 4
                            % FUS
                            Pipe_Jfhs1M{k} = zeros(M(k),1);
                            Pipe_Jfhr1M{k} = zeros(M(k),1);
                    end
                end
            end
            Jfh1M = [blkdiag(Pipe_Jfhs1M{:}); blkdiag(Pipe_Jfhr1M{:})];


            %% fh2
            dfhs2 = cell(npipes,1); dfhr2 = cell(npipes,1);
            for k = 1:npipes
                node2pipe = find(Ah(:,k) == -1); % supply
                pipe2node = find(Ah(:,k) == 1); % return
                dfhs2{k} = Pipe_Ts{k}(1,t+1) - Node_Ts{node2pipe}(t+1); % supply
                dfhr2{k} = Pipe_Tr{k}(1,t+1) - Node_Tr{pipe2node}(t+1); % return
            end
            fhs2 = vertcat(dfhs2{:}); fhr2 = vertcat(dfhr2{:});
            fh2 = [fhs2;fhr2];

            % Jft2Tns Jft2Tnr Jft2Ts Jft2Tr
            Pipe_Jfhs2Tns = cell(npipes,1); Pipe_Jfhs2Tnr = cell(npipes,1);
            Pipe_Jfhr2Tns = cell(npipes,1); Pipe_Jfhr2Tnr = cell(npipes,1);
            Pipe_Jfhs2Ts = cell(npipes,1); Pipe_Jfhs2Tr = cell(npipes,1);
            Pipe_Jfhr2Ts = cell(npipes,1); Pipe_Jfhr2Tr = cell(npipes,1);
            for k = 1:npipes
                Pipe_Jfhs2Tns{k} = zeros(1,nnodes);
                Pipe_Jfhs2Tnr{k} = zeros(1,nnodes);
                Pipe_Jfhr2Tns{k} = zeros(1,nnodes);
                Pipe_Jfhr2Tnr{k} = zeros(1,nnodes);
                Pipe_Jfhs2Ts{k} = zeros(1,M(k)+1);
                Pipe_Jfhs2Tr{k} = zeros(1,M(k)+1);
                Pipe_Jfhr2Ts{k} = zeros(1,M(k)+1);
                Pipe_Jfhr2Tr{k} = zeros(1,M(k)+1);
            end
            
            for k = 1:npipes
                node2pipe = find(Ah(:,k) == -1); % supply
                pipe2node = find(Ah(:,k) == 1); % return
                Pipe_Jfhs2Ts{k}(1) = 1;
                Pipe_Jfhr2Tr{k}(1) = 1;
                Pipe_Jfhs2Tns{k}(node2pipe) = -1;
                Pipe_Jfhr2Tnr{k}(pipe2node) = -1;
            end 

            Jfhs2Tns = vertcat(Pipe_Jfhs2Tns{:}); Jfhr2Tns = vertcat(Pipe_Jfhr2Tns{:}); Jfh2Tns = [Jfhs2Tns;Jfhr2Tns];
            Jfhs2Tnr = vertcat(Pipe_Jfhs2Tnr{:}); Jfhr2Tnr = vertcat(Pipe_Jfhr2Tnr{:}); Jfh2Tnr = [Jfhs2Tnr;Jfhr2Tnr];
            Jfhs2Ts = blkdiag(Pipe_Jfhs2Ts{:}); Jfhr2Ts = blkdiag(Pipe_Jfhr2Ts{:}); Jfh2Ts = [Jfhs2Ts;Jfhr2Ts];
            Jfhs2Tr = blkdiag(Pipe_Jfhs2Tr{:}); Jfhr2Tr = blkdiag(Pipe_Jfhr2Tr{:}); Jfh2Tr = [Jfhs2Tr;Jfhr2Tr];

            %% fh3
            dfh3s = cell(nnodes,1); dfh3r = cell(nnodes,1);

            for k = 1:nnodes
                dfh3s{k} = 0; dfh3r{k} = 0;
            end

            for k = 1:nnodes
                % supply
                if node(k,3) == 1
                    pipe2nodes = find(Ah(k,:)==1);
                    node2pipes = find(Ah(k,:)==-1);
                    for i = 1:length(pipe2nodes)
                        dfh3s{k} = dfh3s{k} + Pipe_M(pipe2nodes(i),t+1)*Pipe_Ts{pipe2nodes(i)}(end,t+1);
                    end
                    for i = 1:length(node2pipes)
                        dfh3s{k} = dfh3s{k} - Pipe_M(node2pipes(i),t+1)*Node_Ts{k}(t+1);
                    end
                elseif node(k,3) == 2
                    pipe2nodes = find(Ah(k,:)==1);
                    node2pipes = find(Ah(k,:)==-1);
                    for i = 1:length(pipe2nodes)
                        dfh3s{k} = dfh3s{k} + Pipe_M(pipe2nodes(i),t+1)*Pipe_Ts{pipe2nodes(i)}(end,t+1);
                    end
                    for i = 1:length(node2pipes)
                        dfh3s{k} = dfh3s{k} - Pipe_M(node2pipes(i),t+1)*Node_Ts{k}(t+1);
                    end
                    dfh3s{k} = dfh3s{k} - Node_M(k,t+1)*Node_Ts{k}(t+1);
                end
                % return
                if node(k,3) == 1
                    pipe2noder = find(Ah(k,:)==-1);
                    node2piper = find(Ah(k,:)==1);
                    for i = 1:length(pipe2noder)
                        dfh3r{k} = dfh3r{k} + Pipe_M(pipe2noder(i),t+1)*Pipe_Tr{pipe2noder(i)}(end,t+1);
                    end
                    for i = 1:length(node2piper)
                        dfh3r{k} = dfh3r{k} - Pipe_M(node2piper(i),t+1)*Node_Tr{k}(t+1);
                    end
                elseif node(k,3) == 0
                    pipe2noder = find(Ah(k,:)==-1);
                    node2piper = find(Ah(k,:)==1);
                    for i = 1:length(pipe2noder)
                        dfh3r{k} = dfh3r{k} + Pipe_M(pipe2noder(i),t+1)*Pipe_Tr{pipe2noder(i)}(end,t+1);
                    end
                    for i = 1:length(node2piper)
                        dfh3r{k} = dfh3r{k} - Pipe_M(node2piper(i),t+1)*Node_Tr{k}(t+1);
                    end
                    % take care
                    dfh3r{k} = dfh3r{k} - Node_M(k,t+1)*Node_Tr{k}(t+1);
                end
            end
            fh3s = vertcat(dfh3s{:});
            fh3r = vertcat(dfh3r{:});
            
            fh3s(ids_source) = [];
            fh3r(ids_load) = [];
            fh3 = [fh3s;fh3r];
            

            % Jfh3Tns Jfh3Tnr
            Node_Jfhs3Tns = cell(nnodes,1); Node_Jfhr3Tnr = cell(nnodes,1);

            for k = 1:nnodes
                Node_Jfhs3Tns{k} = 0; Node_Jfhr3Tnr{k} = 0;
            end
            for k = 1:nnodes
                if node(k,3) == 0
                    Node_Jfhs3Tns{k} = 0;
                elseif node(k,3) == 1
                    node2pipes = find(Ah(k,:)==-1);
                    for i = 1:length(node2pipes)
                        Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Pipe_M(node2pipes(i),t+1);
                    end
                elseif node(k,3) == 2
                    node2pipes = find(Ah(k,:)==-1);
                    for i = 1:length(node2pipes)
                        Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Pipe_M(node2pipes(i),t+1);
                    end
                    Node_Jfhs3Tns{k} = Node_Jfhs3Tns{k} - Node_M(k,t+1);
                end
            end
            
            Jfhs3Tns = blkdiag(Node_Jfhs3Tns{:});
            Jfhs3Tns(ids_source,:) = [];

            for k = 1:nnodes
                if node(k,3) == 1
                    node2piper = find(Ah(k,:)==1);
                    for i = 1:length(node2piper)
                        Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Pipe_M(node2piper(i),t+1);
                    end
                elseif node(k,3) == 0
                    node2piper = find(Ah(k,:)==1);
                    for i = 1:length(node2piper)
                        Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Pipe_M(node2piper(i),t+1);
                    end
                    % take care
                    Node_Jfhr3Tnr{k} = Node_Jfhr3Tnr{k} - Node_M(k,t+1);
                elseif node(k,3) == 2
                    Node_Jfhr3Tnr{k} = 0;
                end
            end
            
            Jfhr3Tnr = blkdiag(Node_Jfhr3Tnr{:});
            Jfhr3Tnr(ids_load,:) = [];

            Jfh3Tns = [Jfhs3Tns;zeros(nsources+nconnects,nnodes)];
            Jfh3Tnr = [zeros(nconnects+nloads,nnodes);Jfhr3Tnr];

            % Jfh3Ts Jfh3Tr
            Pipe_Jfhs3Ts = cell(npipes,1); Pipe_Jfhr3Tr = cell(npipes,1);
            Node_Jfhs3Ts = cell(nnodes,1); Node_Jfhr3Tr = cell(nnodes,1);
            for k = 1:npipes
                Pipe_Jfhs3Ts{k} = zeros(1,M(k)+1);
                Pipe_Jfhr3Tr{k} = zeros(1,M(k)+1);
            end
            for k = 1:nnodes
                if ismember(node(k,3), [1, 2])
                    pipe2nodes = find(Ah(k,:)==1);
                    for i = 1:length(pipe2nodes)
                        Pipe_Jfhs3Ts{pipe2nodes(i)}(1,end) = Pipe_M(pipe2nodes(i),t+1);
                    end
                    Node_Jfhs3Ts{k} = horzcat(Pipe_Jfhs3Ts{:});
                elseif node(k,3) == 0
                    Node_Jfhs3Ts{k} = zeros(1,1);
                end
                for kk = 1:npipes
                    Pipe_Jfhs3Ts{kk} = zeros(1,M(kk)+1);
                    Pipe_Jfhr3Tr{kk} = zeros(1,M(kk)+1);
                end
            end
            for k = 1:nnodes
                if ismember(node(k,3), [0, 1])
                    pipe2noder = find(Ah(k,:)==-1);
                    for i = 1:length(pipe2noder)
                        Pipe_Jfhr3Tr{pipe2noder(i)}(1,end) = Pipe_M(pipe2noder(i),t+1);
                    end
                    Node_Jfhr3Tr{k} = horzcat(Pipe_Jfhr3Tr{:});
                elseif node(k,3) == 2
                    Node_Jfhr3Tr{k} = zeros(1,1); 
                end
                for kk = 1:npipes
                    Pipe_Jfhs3Ts{kk} = zeros(1,M(kk)+1);
                    Pipe_Jfhr3Tr{kk} = zeros(1,M(kk)+1);
                end
            end
            for k = 1:length(ids_source)
                Node_Jfhs3Ts{ids_source(k)} = [];
            end
            Jfhs3Ts = vertcat(Node_Jfhs3Ts{:});
            for k = 1:length(ids_load)
                Node_Jfhr3Tr{ids_load(k)} = [];
            end
            Jfhr3Tr = vertcat(Node_Jfhr3Tr{:});
            Jfh3Ts = [Jfhs3Ts;zeros(nsources+nconnects,N_piece+npipes)];
            Jfh3Tr = [zeros(nconnects+nloads,N_piece+npipes);Jfhr3Tr];

            % Jfh3Mn
            Jfhs3Mn = zeros(nnodes,nnodes); Jfhr3Mn = zeros(nnodes,nnodes);
            
            for k = 1:nnodes
                % supply
                if node(k,3) == 2
                    Jfhs3Mn(k,k) = -Node_Ts{k}(t+1);
                end
                % return
                if node(k,3) == 0
                    Jfhr3Mn(k,k) = -Node_Tr{k}(t+1);
                end
            end
            Jfhs3Mn(ids_source,:) = []; Jfhs3Mn(:,ids_connect) = [];
            Jfhr3Mn(ids_load,:) = []; Jfhr3Mn(:,ids_connect) = [];
            Jfh3Mn = [Jfhs3Mn; Jfhr3Mn];


            % Jfh3M
            Node_Jfhs3M = zeros(nnodes,npipes); Node_Jfhr3M = zeros(nnodes,npipes);
            for k = 1:nnodes
                if ismember(node(k,3),[1,2])   
                    pipe2nodes = find(Ah(k,:)==1);
                    node2pipes = find(Ah(k,:)==-1);
                    for i = 1:length(pipe2nodes)
                        Node_Jfhs3M(k,pipe2nodes(i)) = Pipe_Ts{pipe2nodes(i)}(end,t+1);
                    end
                    for i = 1:length(node2pipes)
                        Node_Jfhs3M(k,node2pipes(i)) = - Node_Ts{k}(t+1);
                    end
                end
            end
            Node_Jfhs3M(ids_source,:) = [];

            for k = 1:nnodes
                if node(k,3) == 1
                    pipe2noder = find(Ah(k,:)==-1);
                    node2piper = find(Ah(k,:)==1);
                    for i = 1:length(pipe2noder)
                        Node_Jfhr3M(k,pipe2noder(i)) = Pipe_Tr{pipe2noder(i)}(end,t+1);
                    end
                    for i = 1:length(node2piper)
                        Node_Jfhr3M(k,node2piper(i)) = - Node_Tr{k}(t+1);
                    end
                elseif node(k,3) == 0
                    pipe2noder = find(Ah(k,:)==-1);
                    node2piper = find(Ah(k,:)==1);
                    for i = 1:length(pipe2noder)
                        Node_Jfhr3M(k,pipe2noder(i)) = Pipe_Tr{pipe2noder(i)}(end,t+1);
                    end
                    for i = 1:length(node2piper)
                        Node_Jfhr3M(k,node2piper(i)) = -Node_Tr{k}(t+1);
                    end
                end
            end
            Node_Jfhr3M(ids_load,:) = [];
            Jfh3M = [Node_Jfhs3M; Node_Jfhr3M];


            %% fh4
            dfh4 = zeros(nnodes,1);
            for k = 1:nnodes
                dfh4(k) = C*Node_M(k,t+1)*(Node_Ts{k}(t+1)-Node_Tr{k}(t+1))/Pbase-Node_Phi(k,t+1);
            end
            dfh4(ids_connect,:) = [];
            fh4 = dfh4;

            % Jfh4phin
            Node_Jfh4phin = cell(nnodes,1);
            for k = 1:nnodes
                Node_Jfh4phin{k} = -1;
            end
            Jfh4phin = blkdiag(Node_Jfh4phin{:});
            Jfh4phin(ids_connect,:) = []; Jfh4phin(:,ids_connect) = [];

            % Jfh4Tns Jfh4Tnr
            Node_Jfh4Tns = cell(nnodes,1); Node_Jfh4Tnr = cell(nnodes,1);
            for k = 1:nnodes
                if node(k,3) == 0
                    Node_Jfh4Tns{k} = C*Node_M(k,t+1)/Pbase;
                    Node_Jfh4Tnr{k} = -C*Node_M(k,t+1)/Pbase;
                elseif node(k,3) == 1
                    Node_Jfh4Tns{k} = 0;    
                    Node_Jfh4Tnr{k} = 0;
                elseif node(k,3) == 2
                    Node_Jfh4Tns{k} = C*Node_M(k,t+1)/Pbase;
                    Node_Jfh4Tnr{k} = -C*Node_M(k,t+1)/Pbase;
                end
            end
            Jfh4Tns = blkdiag(Node_Jfh4Tns{:});
            Jfh4Tnr = blkdiag(Node_Jfh4Tnr{:});
            Jfh4Tns(ids_connect,:) = [];
            Jfh4Tnr(ids_connect,:) = [];

            % Jfh4Mn
            Jfh4Mn = zeros(nnodes,nnodes);
            for k = 1:nnodes
                Jfh4Mn(k,k) = C*(Node_Ts{k}(t+1)-Node_Tr{k}(t+1))/Pbase;
            end
            Jfh4Mn(ids_connect,:) = []; Jfh4Mn(:,ids_connect) = [];

            %% fh5
            dfh5 = zeros(nnodes,1);
            for k = 1:nnodes
                M_pipe2node = 0; M_node2pipe = 0;
                pipe2node = find(Ah(k,:)==1);
                node2pipe = find(Ah(k,:)==-1);
                % ------------------ take care ------------------- %
                if node(k,3) == 0
                    for i = 1:length(pipe2node)
                        M_pipe2node = M_pipe2node + Pipe_M(pipe2node(i),t+1);
                    end
                    for i = 1:length(node2pipe)
                        M_node2pipe = M_node2pipe + Pipe_M(node2pipe(i),t+1);
                    end
                    dfh5(k) = M_pipe2node - M_node2pipe + Node_M(k,t+1);
                else
                    for i = 1:length(pipe2node)
                        M_pipe2node = M_pipe2node + Pipe_M(pipe2node(i),t+1);
                    end
                    for i = 1:length(node2pipe)
                        M_node2pipe = M_node2pipe + Pipe_M(node2pipe(i),t+1);
                    end
                    dfh5(k) = M_pipe2node - M_node2pipe - Node_M(k,t+1);
                end
            end
            fh5 = vertcat(dfh5(:));

            % Jfh5Mn Jfh5M
            Jfh5Mn = zeros(nnodes,nnodes);
            Pipe_Jfh5M = cell(npipes,1); 
            for k = 1:npipes
                Pipe_Jfh5M{k} = zeros(nnodes,1);
            end
            for k = 1:nnodes
                pipe2node = find(Ah(k,:)==1);
                node2pipe = find(Ah(k,:)==-1);
                for i = 1:length(pipe2node)
                    Pipe_Jfh5M{pipe2node(i)}(k,1) = 1;
                end
                for i = 1:length(node2pipe)
                    Pipe_Jfh5M{node2pipe(i)}(k,1) = -1;
                end
                if node(k,3) == 0
                    Jfh5Mn(k,k) = 1;
                else
                    Jfh5Mn(k,k) = -1;
                end 
            end
            Jfh5Mn(:,ids_connect) = []; 
            Jfh5M = horzcat(Pipe_Jfh5M{:}); 


            % if isAnnular == 1
            %     % dfh5(1:npipes,1) = Ah(2:nnodes,:)*Pipe_M(:,t+1) - Node_M(2:nnodes,t+1);
            %     dfh5(1:npipes,1) = Ah(setdiff(1:nnodes,ids_balance_source),:)*Pipe_M(:,t+1) - Node_M(setdiff(1:nnodes,ids_balance_source),t+1);
            %     dfh5(npipes+1,1) = Bh*(Kf.*abs(Pipe_M(:,t+1)).*Pipe_M(:,t+1));
            % elseif isDendritic == 1
            %     dfh5 = Ah*Pipe_M(:,t+1) - Node_M(:,t+1);
            % end
            % fh5 = dfh5; 

            % % Jfh5Mn
            % if isAnnular == 1
            %     Jfh5Mn_Ah = -eye(nnodes,nnodes);
            %     Jfh5Mn_Ah(ids_source,:) = []; Jfh5Mn_Ah(:,ids_connect) = []; 
            %     Jfh5Mn_Bh = zeros(1,nnodes);
            %     Jfh5Mn_Bh(1,ids_connected) = [];
            %     Jfh5Mn = [Jfh5Mn_Ah;Jfh5Mn_Bh];
            % elseif isDendritic == 1
            %     Jfh5Mn = -eye(nnodes,nnodes);
            %     Jfh5Mn(:,ids_connect) = []; 
            % end
            % % Jfh5M 
            % if isAnnular == 1
            %     % Jfh5M = [Ah(2:nnodes,:); 2*Bh.*(Kf'.*abs(Pipe_M(:,t+1)'))];
            %     Jfh5M = [Ah(setdiff(1:nnodes,ids_balance_source),:); 2*Bh.*(Kf'.*abs(Pipe_M(:,t+1)'))];
            %     Jfh5M = full(Jfh5M);
            % elseif isDendritic == 1
            %     Jfh5M = full(Ah);
            % end

            %% fh6
            dfh6 = (-Ah')*Node_H(:,t+1) - Pipe_H(:,t+1);
            fh6 = dfh6;

            % Jfh6Hn Jfh6H
            Jfh6Hn = full(-Ah');
            Jfh6H = -eye(npipes,npipes);

            %% fh7
            fh7 = Pipe_H(:,t+1) - Kf.*abs(Pipe_M(:,t+1)).*Pipe_M(:,t+1);
            % Jfh7H
            Pipe_Jfh7M = zeros(npipes,1);
            for k = 1:npipes
                Pipe_Jfh7M(k) = -2*Kf(k)*abs(Pipe_M(k,t+1));
            end
            Jfh7M = diag(Pipe_Jfh7M(:,1));
            Jfh7H = eye(npipes,npipes);

            %% fh8
            dfhphin8 = Node_Phi(:,t+1) - Set_Phind(ceil((tau*t)/(6*60))+1,1:nnodes)';
            dfhphin8(1) = Node_Phi(1,t+1) - Phi_CHP1_0;
            dfhphin8([ids_balance_source; ids_connect]) = [];

            dfhTns8 = zeros(length(ids_source),1);
            dfhTnr8 = zeros(length(ids_load),1);
            dfhHn8 = zeros(length(ids_balance_source),1);

            for i = 1:length(ids_source)
                dfhTns8(i) = Node_Ts{ids_source(i)}(t+1) - Set_Tsnd(ceil((tau*t)/(6*60))+1,i); 
            end
            for i = 1:length(ids_load)
                dfhTnr8(i) = Node_Tr{ids_load(i)}(t+1) - Set_Trnd(ceil((tau*t)/(6*60))+1,i); 
            end
            for i = 1:length(ids_balance_source)
                dfhHn8(i) = Node_H(ids_balance_source(i),t+1) - (-1e-5*Pipe_M(223,t+1)^2 - 3e-3*Pipe_M(223,t+1) + 300);
            end

            fh8 = [dfhphin8; dfhTns8; dfhTnr8; dfhHn8];

            % Jfh8
            Jfhphin8_phin = eye(nnodes,nnodes);
            Jfhphin8_phin([ids_balance_source;ids_connect],:) = []; Jfhphin8_phin(:,ids_connect) = [];
            JfhTns8_Tns = eye(nnodes,nnodes);
            JfhTns8_Tns([ids_load;ids_connect],:) = []; 
            JfhTnr8_Tnr = eye(nnodes,nnodes);
            JfhTnr8_Tnr([ids_source;ids_connect],:) = [];
            JfhHn8_Hn = eye(nnodes,nnodes);
            JfhHn8_Hn([ids_load;ids_connect;ids_unbalance_source],:) = [];

            Jfh8_phin = [Jfhphin8_phin; zeros(nsources+nloads+1,nnodes-nconnects)];
            Jfh8_Tns = [zeros(nloads+nsources-1,nnodes); JfhTns8_Tns; zeros(nloads+1,nnodes)];
            Jfh8_Tnr = [zeros(nloads+2*nsources-1,nnodes); JfhTnr8_Tnr; zeros(1,nnodes)];
            Jfh8_Hn = [zeros(2*nloads+2*nsources-1,nnodes); JfhHn8_Hn];

            %% X = -J\d
            d_thermal = [fh1;fh2;fh3;fh4;fh5;fh6;fh7;fh8];
            J_thermal = [zeros(2*N_piece,3*nnodes-nconnects) Jfh1Ts Jfh1Tr zeros(2*N_piece,nnodes-nconnects) Jfh1M zeros(2*N_piece,nnodes+npipes);
                        zeros(2*npipes,nnodes-nconnects) Jfh2Tns Jfh2Tnr Jfh2Ts Jfh2Tr zeros(2*npipes,2*npipes+2*nnodes-nconnects);
                        zeros(nnodes+nconnects,nnodes-nconnects) Jfh3Tns Jfh3Tnr Jfh3Ts Jfh3Tr Jfh3Mn Jfh3M zeros(nnodes+nconnects,nnodes+npipes);
                        Jfh4phin Jfh4Tns Jfh4Tnr zeros(nnodes-nconnects,2*N_piece+2*npipes) Jfh4Mn zeros(nnodes-nconnects, nnodes+2*npipes);
                        zeros(nnodes,2*N_piece+2*npipes+3*nnodes-nconnects) Jfh5Mn Jfh5M zeros(nnodes,nnodes+npipes);
                        zeros(nnodes,2*N_piece+3*npipes+4*nnodes-2*nconnects) Jfh6Hn Jfh6H;
                        zeros(npipes,2*N_piece+2*npipes+4*nnodes-2*nconnects) Jfh7M zeros(npipes,nnodes) Jfh7H;
                        Jfh8_phin Jfh8_Tns Jfh8_Tnr zeros(2*nnodes-2*nconnects,2*N_piece+3*npipes+nnodes-nconnects) Jfh8_Hn zeros(2*nnodes-2*nconnects,npipes)];
            dX_thermal = -sparse(J_thermal)\d_thermal;
            thermal_err = max(abs(d_thermal));

            delta_Node_Phi = dX_thermal(1:nsources+nloads);
            delta_Node_Ts = dX_thermal(nsources+nloads+1:nnodes+nsources+nloads);
            delta_Node_Tr = dX_thermal(nnodes+nsources+nloads+1:2*nnodes+nsources+nloads);
            delta_Pipe_Ts = dX_thermal(2*nnodes+nsources+nloads+1:2*nnodes+nsources+nloads+N_piece+npipes);
            delta_Pipe_Tr = dX_thermal(2*nnodes+nsources+nloads+N_piece+npipes+1:2*nnodes+nsources+nloads+2*N_piece+2*npipes);
            delta_Node_M = dX_thermal(2*nnodes+nsources+nloads+2*N_piece+2*npipes+1:3*nnodes+nsources+nloads+2*N_piece+2*npipes-nconnects);
            delta_Pipe_M = dX_thermal(3*nnodes+nsources+nloads+2*N_piece+2*npipes-nconnects+1:3*nnodes+nsources+nloads+2*N_piece+3*npipes-nconnects);
            delta_Node_H = dX_thermal(3*nnodes+nsources+nloads+2*N_piece+3*npipes-nconnects+1:4*nnodes+nsources+nloads+2*N_piece+3*npipes-nconnects);
            delta_Pipe_H = dX_thermal(4*nnodes+nsources+nloads+2*N_piece+3*npipes-nconnects+1:4*nnodes+nsources+nloads+2*N_piece+4*npipes-nconnects);

            % ids_source differ in cases
            Node_Phi(1,t+1) = Node_Phi(1,t+1) + delta_Node_Phi(1);
            Node_Phi(224,t+1) = Node_Phi(224,t+1) + delta_Node_Phi(114);
            Node_Phi(ids_load,t+1) = Node_Phi(ids_load,t+1) + delta_Node_Phi(setdiff(1:length(delta_Node_Phi),[1,114]));

            Node_M(1,t+1) = Node_M(1,t+1) + delta_Node_M(1);
            Node_M(224,t+1) = Node_M(224,t+1) + delta_Node_M(114);
            Node_M(ids_load,t+1) = Node_M(ids_load,t+1) + delta_Node_M(setdiff(1:length(delta_Node_M),[1,114]));

            for k = 1:nnodes
                Node_Ts{k}(t+1) = Node_Ts{k}(t+1) + delta_Node_Ts(k);
                Node_Tr{k}(t+1) = Node_Tr{k}(t+1) + delta_Node_Tr(k);
                Node_H(k,t+1) = Node_H(k,t+1) + delta_Node_H(k);
            end
            for k = 1:npipes
                for i = 1:(M(k)+1)
                    delta_id = 0;
                    for i1 = 1:(k-1)
                        delta_id = delta_id + (M(i1)+1);
                    end
                    delta_id = delta_id + i;
                    Pipe_Ts{k}(i,t+1) = Pipe_Ts{k}(i,t+1) + delta_Pipe_Ts(delta_id);
                    Pipe_Tr{k}(i,t+1) = Pipe_Tr{k}(i,t+1) + delta_Pipe_Tr(delta_id);
                end
            end
            for k = 1:npipes
                Pipe_M(k,t+1) = Pipe_M(k,t+1) + delta_Pipe_M(k);
                Pipe_H(k,t+1) = Pipe_H(k,t+1) + delta_Pipe_H(k);
            end
        end

        %%  1 - CHP2 heat slack node
        Phi_CHP2 = Node_Phi(224,t+1);
        z2 = 1.1; Pcon2 = 180;
        P_CHP2 = Pcon2 - Phi_CHP2/z2;

        %% EPS
        [baseMVA,bus,gen,branch,success,et] = runpf(EPSdata);
        U = bus(:,8); cita = bus(:,9); S = zeros(length(branch(:,1)));
        for k = 1:length(branch(:,1))
            S(branch(k,1),branch(k,2)) = abs(branch(k,14)+1i*branch(k,15));
            S(branch(k,2),branch(k,1)) = abs(branch(k,16)+1i*branch(k,17));
        end
        nbus = length(bus(:,1));


        %% 224 - CHP1 electric slack bus
        P_CHP1 = gen(1,2);
        Phi_CHP1 = P_CHP1*Cm1;
        Phi_CHP1_err = abs(Phi_CHP1_0-Phi_CHP1);
        Phi_CHP1_0 = Phi_CHP1;

    end
    

    %% record power
    for i = 1:nbus
        Ut{i}(t+1) = U(i);
        citat{i}(t+1) = cita(i);
    end
    St{t+1} = S;
    P_hslack(t+1) = P_CHP2; 
    Phi_hslack(t+1) = Phi_CHP2;
    P_eslack(t+1) = P_CHP1;
    Phi_eslack(t+1) = Phi_CHP1;
end

t = 2:N+1;
%% Fig
figure(1);
subplot(2,1,1);
for i = 1:nnodes
    plot(t,Node_M(i,t));hold on;
end
title('NodeM-t'); xlabel('t'); ylabel('M(kg/s)');

subplot(2,1,2);
for i = 1:nnodes
    plot(t,Node_H(i,t));hold on;
end
title('NodeH-t'); xlabel('t'); ylabel('H(m)');

figure(2);
subplot(2,1,1);
for i = 1:nnodes
    plot(t,Node_Ts{i}(t));hold on;
end
title('NodeTs-t'); xlabel('t'); ylabel('Ts(C)');

subplot(2,1,2);
for i = 1:nnodes
    plot(t,Node_Tr{i}(t));hold on;
end
title('NodeTr-t'); xlabel('t'); ylabel('Tr(C)');

figure(3);
subplot(2,1,1);
plot(t,P_hslack(t));hold on;
plot(t,P_eslack(t));hold on;
title('CHP P-t'); xlabel('t'); ylabel('P(MW)');

subplot(2,1,2);
plot(t,Phi_hslack(t));hold on;
plot(t,Phi_eslack(t));hold on;
title('CHP Phi-t'); xlabel('t'); ylabel('Phi(MW)');

figure(4);
subplot(2,1,1);
for i = 1:nbus
    plot(t,Ut{i}(t));hold on;
end
title('U-t'); xlabel('t'); ylabel('U(V)');

subplot(2,1,2);
for i = 1:nbus
    plot(t,citat{i}(t));hold on;
end
title('cita-t'); xlabel('t'); ylabel('cita(degree)');
