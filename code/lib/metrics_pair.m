function [c, r] = metrics_pair(A, B)
%METRICS_PAIR  Mean-centred correlation and RMSE between two fields.
%
%   c : Frobenius cosine similarity after removing the mean of each field
%   r : RMSE between the mean-centred fields
%   Both are NaN if either input contains NaN.

if any(isnan(B(:))) || any(isnan(A(:)))
    c = NaN; r = NaN; return;
end
A = double(A); B = double(B);
A = A - mean(A, 'all');
B = B - mean(B, 'all');
c = sum(A(:) .* B(:)) / (norm(A(:)) * norm(B(:)) + 1e-12);
D = A - B;
r = sqrt(mean(D(:).^2));
end
