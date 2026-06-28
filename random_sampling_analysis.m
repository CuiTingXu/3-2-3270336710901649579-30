function random_sampling_analysis(sampling_times, output_filename)
    %RANDOM_SAMPLING_ANALYSIS 从0-100有放回随机抽5个数，保留2个最小值计算平均数及概率
    %   sampling_times: 抽样次数，默认为10000
    %   output_filename: 输出Excel文件名，默认为'RandomSamplingResults.xlsx'
    
    % 参数设置
    if nargin < 1 || isempty(sampling_times)
        sampling_times = 10000;
    end
    if nargin < 2 || isempty(output_filename)
        output_filename = 'RandomSamplingResults.xlsx';
    end
    
    fprintf('开始 %d 次随机抽样...\n', sampling_times);
    tic;
    
    % 生成随机样本（有放回）
    all_samples = zeros(sampling_times, 5);
    for i = 1:sampling_times
        random_nums = randi([0, 100], 1, 5);
        all_samples(i, :) = sort(random_nums);
    end
    
    % 计算平均数（保留1位小数）
    kept_nums = all_samples(:, 1:2);
    averages = round(mean(kept_nums, 2), 1);
    
    % 计算概率
    [unique_avgs, ~, idx] = unique(averages);
    counts = accumarray(idx, 1);
    probabilities = counts(idx) / sampling_times;
    
    % 创建表格（英文变量名，中文表头）
    result_table = table((1:sampling_times)', ...
                         all_samples(:, 1), ...
                         all_samples(:, 2), ...
                         all_samples(:, 3), ...
                         all_samples(:, 4), ...
                         all_samples(:, 5), ...
                         averages, ...
                         probabilities, ...
                         'VariableNames', {'XuHao', 'YangBen1', 'YangBen2', 'YangBen3', 'YangBen4', 'YangBen5', 'PingJunShu', 'GaiLv'});
    
    % 导出Excel
    writetable(result_table, output_filename);
    
    % 输出摘要
    elapsed = toc;
    fprintf('完成！耗时 %.2f 秒\n', elapsed);
    fprintf('结果已保存: %s\n', output_filename);
    fprintf('平均数范围: %.1f ~ %.1f\n', min(averages), max(averages));
    fprintf('共 %d 种不同平均数\n', length(unique_avgs));
end