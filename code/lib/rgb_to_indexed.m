function [im, map] = rgb_to_indexed(rgb)
%RGB_TO_INDEXED  Quantise an RGB frame onto a 6x6x6 colour cube.
%
%   Base-MATLAB stand-in for rgb2ind, which lives in the Image Processing
%   Toolbox. 216 colours is ample for the smooth colormaps used here, and it
%   keeps the animated GIF toolbox-free.

if isinteger(rgb)
    rgb = double(rgb) / 255;      % getframe returns uint8
else
    rgb = double(rgb);            % already in [0 1]
end
q = round(min(max(rgb, 0), 1) * 5);                 % 0..5 per channel

im = uint8(q(:,:,1) * 36 + q(:,:,2) * 6 + q(:,:,3));

k   = (0:215)';
map = [floor(k/36), mod(floor(k/6), 6), mod(k, 6)] / 5;
end
