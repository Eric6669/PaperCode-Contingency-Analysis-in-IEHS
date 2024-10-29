% % 指定文件路径
% filePath1 = 'Exp6\HTS+IEHS\p2-30mm-1000m-1\Hn.mat'; 
% filePath2 = 'Exp6\HTS+IEHS\p2-30mm-1000m-M1-0.5\Hn.mat'; 
% filePath3 = 'Exp6\HTS+IEHS\p2-30mm-1000m-0.1\Hn.mat'; 
% 
% % 读取 .mat 文件
% data1 = load(filePath1);
% data1 = data1.Node_H(:,3602:25201)';
% 
% data2 = load(filePath2);
% data2 = data2.Node_H(:,7202:50401)';
% 
% data3 = load(filePath3);
% data3 = data3.Node_H(:,36002:252001)';


filePath1 = 'Exp6\HTS+IEHS\p2-30mm-1000m-1\Tsn.mat'; 
filePath2 = 'Exp6\HTS+IEHS\p2-30mm-1000m-M1-0.5\Tsn.mat'; 
filePath3 = 'Exp6\HTS+IEHS\p2-30mm-1000m-0.1\Tsn.mat'; 

data1 = load(filePath1);
data1 = data1.Node_Ts{7}(3602:25201);

data2 = load(filePath2);
data2 = data2.Node_Ts{7}(7202:50401);

data3 = load(filePath3);
data3 = data3.Node_Ts{7}(36002:252001);


% 设置6小时的总时间
total_time = 6 * 3600;      % 6小时转换为秒

% 创建每组数据的时间向量
time1 = linspace(0, total_time, size(data1, 1))';
time2 = linspace(0, total_time, size(data2, 1))';
time3 = linspace(0, total_time, size(data3, 1))';

% 使用时间步长为1s的数据时间点作为基准时间
common_time = time1;

% 将 data2 和 data3 插值到基准时间上
data2_interp = interp1(time2, data2, common_time, 'linear');
data3_interp = interp1(time3, data3, common_time, 'linear');


data1(data1 == 0) = NaN;
data2_interp(data2_interp == 0) = NaN;
data3_interp(data3_interp == 0) = NaN;


% 计算平均相对误差
relative_error2 = abs(data2_interp - data3_interp) ./ abs(data3_interp);  % 每个元素的相对误差
average_relative_error2 = mean(relative_error2(~isnan(relative_error2))) * 100;  % 百分比

relative_error1 = abs(data1 - data3_interp) ./ abs(data3_interp);  % 每个元素的相对误差
average_relative_error1 = mean(relative_error1(~isnan(relative_error1))) * 100;  % 百分比

% 输出结果
fprintf('平均相对误差: %.2f%%\n', average_relative_error2);
fprintf('平均相对误差: %.2f%%\n', average_relative_error1);
