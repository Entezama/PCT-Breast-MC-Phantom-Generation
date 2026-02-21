%% amirphant_v4_mixcontrol.m
% Phantom generator with fixed 1s (Adipose) fraction
% and adjustable 2–3 mix ratio within the remaining region
% parameters should be adjusted

%% ---------------- Parameters ----------------
frac1 = 0.2;        % Fixed fraction of 1s (Adipose)
frac2 = 0.5;        % Fraction of 2s within the non-1 region (e.g., 0.5 = 50%)
frac3 = 0.5;        % Fraction of 3s within the non-1 region (must satisfy frac2 + frac3 = 1)

N = 400;             % total voxels in XY (e.g. 20x20)
Nz = 20;             % number of slices in Z

% Material names and densities
materials = {'Adipose','Gland','Bone'};
densities = [0.93, 1.04, 0.40];

% Geometry
voxel_size = 0.5;   % cm
start_coord = -1.5; % cm

%% ---------------- Derived Counts ----------------
% Fixed number of 1s
n1 = round(frac1 * N);

% Remaining voxels (to be shared between 2 and 3)
remaining = N - n1;

% Apply user-defined 2–3 ratio
n2 = round(frac2 * remaining);
n3 = remaining - n2;

%% ---------------- Create Phantom ----------------
rows = floor(sqrt(N));
cols = ceil(N / rows);
pattern2D = ones(rows, cols); % initialize with 1s

% Distance from center
[rr, cc] = ndgrid(1:rows, 1:cols);
center_r = (rows + 1) / 2;
center_c = (cols + 1) / 2;
dist = sqrt((rr - center_r).^2 + (cc - center_c).^2);

[~, idx] = sort(dist(:));

% Assign the non-1 (center) region
non1_idx = idx(1:remaining);

% Compute how many should be 2 and 3
n2_idx = non1_idx(1:n2);
n3_idx = non1_idx(n2+1:end);

pattern2D(n2_idx) = 2;
pattern2D(n3_idx) = 3;

%% ---------------- Replicate to 3D ----------------
phantom3D = repmat(pattern2D, 1, 1, Nz);

%% ---------------- Write egsphant ----------------
x = start_coord : voxel_size : start_coord + cols * voxel_size;
y = start_coord : voxel_size : start_coord + rows * voxel_size;
z = 0 : voxel_size : Nz * voxel_size;

outfile = 'phantom_mixcontrol.egsphant';
fid = fopen(outfile, 'w');

fprintf(fid, ' %d\n', numel(materials)); % number of materials

for i = 1:numel(materials)
    fprintf(fid, '%-25s\n', materials{i});
end

fprintf(fid, '   0.00000000       0.00000000    \n');
fprintf(fid, '   %d    %d    %d\n', cols, rows, Nz);

fprintf(fid, ' %s\n', sprintf('%16.8f', x));
fprintf(fid, ' %s\n', sprintf('%16.8f', y));
fprintf(fid, ' %s\n', sprintf('%16.8f', z));

% Material numbers
for zslice = 1:Nz
    for r = 1:rows
        fprintf(fid, '%s\n', strrep(num2str(phantom3D(r,:,zslice)), ' ', ''));
    end
    fprintf(fid, '\n');
end

% Densities
for zslice = 1:Nz
    for r = 1:rows
        rowMaterials = phantom3D(r,:,zslice);
        rowDensities = densities(rowMaterials);
        fprintf(fid, '%s\n', sprintf('%16.13f', rowDensities));
    end
    fprintf(fid, '\n');
end

fclose(fid);
disp(['EGSphant file written: ', outfile]);
