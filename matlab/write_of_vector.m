function write_of_vector(casedir, name, x, y, z, F)
    fp = fullfile(casedir, '0', name);
    fid = fopen(fp, 'w');
    fprintf(fid, 'FoamFile\n{\n');
    fprintf(fid, '    version     2.0;\n');
    fprintf(fid, '    format      ascii;\n');
    fprintf(fid, '    class       volVectorField;\n');
    fprintf(fid, '    object      %s;\n', name);
    fprintf(fid, '}\n\n');
    fprintf(fid, 'dimensions      [1 -2 -2 0 0 0 0];\n\n');
    nx = length(x); ny = length(y); nz = length(z);
    N = nx * ny * nz;
    fprintf(fid, 'internalField   nonuniform List<vector>\n');
    fprintf(fid, '%d\n(\n', N);
    for k = 1:nz
        for j = 1:ny
            for i = 1:nx
                fprintf(fid, '(%e %e %e)\n', ...
                    F(i,j,k,1), F(i,j,k,2), F(i,j,k,3));
            end
        end
    end
    fprintf(fid, ')\n;\n\n');
    fprintf(fid, 'boundaryField\n{\n');
    fprintf(fid, '    ".*"\n    {\n');
    fprintf(fid, '        type            calculated;\n');
    fprintf(fid, '        value           uniform (0 0 0);\n');
    fprintf(fid, '    }\n}\n');
    fclose(fid);
end
