package spatial;

import com.sun.jna.Library;
import com.sun.jna.Native;
import com.sun.jna.Pointer;
import com.sun.jna.NativeLong;
import com.sun.jna.*;

public interface SpatialNative extends Library {
    
    SpatialNative INSTANCE = (SpatialNative) Native.load(
        "spatial",
        SpatialNative.class
    );
    
    void get_identity(double[] arr);
    
    void get_translation(double tx, double ty, double tz, double[] arr);
    
    void get_rotation_z(double angle, double[] arr);
    
    void get_scale(double sx, double sy, double sz, double[] arr);
    
    void create_transform(double tx, double ty, double tz,
                         double rx, double ry, double rz,
                         double sx, double sy, double sz,
                         double[] arr);
    
    void compute_field(int nx, int ny, double center_x, double center_y, 
                      double sigma, double[] field);
    
    void compute_animated_grid(int nx, int ny, double spacing, double time,
                             double amplitude, double frequency, double[] vertices);
}