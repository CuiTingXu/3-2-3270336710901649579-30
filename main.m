function random_sampling_analysis(sampling_times, output_filename)
    %RANDOM_SAMPLING_ANALYSIS 从0-100有放回随机抽5个数，保留2个最小值计算平均数及概率
    %   sampling_times: 抽样次数，默认为10000
    %   output_filename: 输出CSV文件名，默认为'RandomSamplingResults.csv'
    
    clc;clear;
    % 参数设置
    if nargin < 1 || isempty(sampling_times)
        sampling_times = 10510100501;
    end
    if nargin < 2 || isempty(output_filename)
        output_filename = 'RandomSamplingResults.csv';
    end
    
    % 确保文件名有.csv扩展名
    [~, ~, ext] = fileparts(output_filename);
    if isempty(ext)
        output_filename = [output_filename, '.csv'];
    end
    
    % 显示抽样规模
    fprintf('开始 %.4e 次随机抽样...\n', sampling_times);
    fprintf('这是一个超大规模的抽样任务\n');
    overall_start = tic;
    
    % 可能的平均数范围：从0到100，保留1位小数
    % 两个最小值平均，最小0，最大100，步长0.5
    possible_values = 0:0.5:100;
    num_possible = length(possible_values);
    
    fprintf('可能的平均数范围: 0 ~ 100, 步长0.5, 共%d种可能\n', num_possible);
    
    % 初始化计数器（使用uint64避免溢出）
    counts = zeros(num_possible, 1, 'uint64');
    
    % 创建映射表，用于快速查找平均值对应的索引
    avg_to_idx = containers.Map(possible_values, 1:num_possible);
    
    % 设置报告点
    report_points = [100, 1000, 10000, 100000, 1000000, 5000000, 10000000, 50000000, 100000000];
    next_report_idx = 1;
    
    % 开始抽样
    fprintf('\n开始抽样...\n');
    
    for i = 1:sampling_times
        % 生成5个随机数（0-100），排序
        random_nums = sort(randi([0, 100], 1, 5));
        
        % 保留2个最小值，计算平均数（保留1位小数）
        kept_nums = random_nums(1:2);
        avg = round(mean(kept_nums), 1);
        
        % 更新计数
        idx = avg_to_idx(avg);
        counts(idx) = counts(idx) + 1;
        
        % 在指定次数后显示进度和速度
        if next_report_idx <= length(report_points) && i == report_points(next_report_idx)
            elapsed = toc(overall_start);
            speed = i / elapsed;  % 次/秒
            
            fprintf('已完成: %d 次 (%.2e), 耗时: %.2f 秒, 速度: %.0f 次/秒\n', ...
                i, i, elapsed, speed);
            
            % 如果是100万次，显示预估总时间
            if i == 1000000
                estimated_total_seconds = sampling_times / speed;
                estimated_hours = estimated_total_seconds / 3600;
                fprintf('【基于100万次的速度估算】\n');
                fprintf('总次数: %.4e, 预估总耗时: %.2f 小时 (约 %.1f 天)\n', ...
                    sampling_times, estimated_hours, estimated_hours/24);
            end
            
            next_report_idx = next_report_idx + 1;
        end
        
        % 每1000万次保存一次中间结果并检查概率和
        if mod(i, 10000000) == 0
            % 计算当前概率（使用double避免整数除法）
            current_probs = double(counts) / double(i);
            
            % 检查概率和
            current_sum = sum(current_probs);
            fprintf('当前 (%d 次) 概率总和: %.10f (差值: %.2e)\n', ...
                i, current_sum, current_sum - 1);
            
            % 只保留出现过的平均数
            non_zero = counts > 0;
            temp_table = table(possible_values(non_zero)', ...
                              counts(non_zero), ...
                              current_probs(non_zero), ...
                              'VariableNames', {'PingJunShu', 'CiShu', 'GaiLv'});
            
            % 保存中间结果
            temp_filename = sprintf('temp_results_%d.csv', i);
            writetable(temp_table, temp_filename);
            fprintf('中间结果已保存: %s\n', temp_filename);
        end
    end
    
    % 最终统计
    fprintf('\n抽样完成，开始最终统计...\n');
    
    % 计算概率（使用double避免整数除法）
    probabilities = double(counts) / double(sampling_times);
    
    % 只保留出现过的平均数
    non_zero = counts > 0;
    final_avgs = possible_values(non_zero);
    final_counts = counts(non_zero);
    final_probs = probabilities(non_zero);
    
    % 检查概率总和
    total_prob = sum(final_probs);
    fprintf('\n【概率检查】\n');
    fprintf('概率总和: %.10f\n', total_prob);
    
    if abs(total_prob - 1) > 1e-10
        fprintf('警告：概率总和不是1，差值为: %.2e\n', total_prob - 1);
        fprintf('可能原因：浮点数精度误差\n');
    else
        fprintf('✓ 概率总和为1，符合预期\n');
    end
    
    % 验证总次数
    total_count = sum(double(final_counts));
    fprintf('总次数: %.0f (应等于 %.0f)\n', total_count, double(sampling_times));
    
    if abs(total_count - sampling_times) > 1
        fprintf('警告：次数不匹配！\n');
    end
    
    % 创建结果表格
    result_table = table(final_avgs', final_counts, final_probs, ...
        'VariableNames', {'PingJunShu', 'CiShu', 'GaiLv'});
    
    % 导出最终结果
    writetable(result_table, output_filename);
    
    % 总耗时
    total_time = toc(overall_start);
    total_hours = total_time / 3600;
    
    % 输出详细摘要
    fprintf('\n%s\n', repmat('=', 1, 60));
    fprintf('【超大规模抽样最终统计结果】\n');
    fprintf('总抽样次数: %.4e\n', sampling_times);
    fprintf('不同平均数个数: %d\n', length(final_avgs));
    fprintf('平均数范围: %.1f ~ %.1f\n', min(final_avgs), max(final_avgs));
    fprintf('总耗时: %.2f 秒 (%.2f 小时)\n', total_time, total_hours);
    fprintf('平均速度: %.0f 次/秒\n', sampling_times/total_time);
    fprintf('结果已保存: %s\n', output_filename);
    fprintf('%s\n', repmat('=', 1, 60));
    
    % 显示前20个结果作为预览（按概率排序）
    fprintf('\n【结果预览】(前20行，按概率排序)\n');
    
    [sorted_probs, sort_idx] = sort(final_probs, 'descend');
    preview_rows = min(20, length(sorted_probs));
    
    preview_table = table(final_avgs(sort_idx(1:preview_rows))', ...
                         final_counts(sort_idx(1:preview_rows)), ...
                         sorted_probs(1:preview_rows), ...
                         'VariableNames', {'PingJunShu', 'CiShu', 'GaiLv'});
    disp(preview_table);
    
    if length(final_probs) > preview_rows
        fprintf('... 共 %d 行 ...\n', length(final_probs));
    end
end