! spatial.f90
! Spatial computation library with matrix operations
! Compile: gfortran -shared -fPIC -o libspatial.dylib spatial.f90

module spatial_core
    implicit none
    
    ! Spatial point in 3D
    type :: Point3D
        real(8) :: x, y, z
    end type Point3D
    
    ! Spatial transformation matrix (4x4)
    type :: TransformMatrix
        real(8) :: m(4, 4)
    end type TransformMatrix

contains

    ! Multiply two 4x4 matrices
    function matmul_4x4(A, B) result(C)
        real(8), intent(in) :: A(4, 4), B(4, 4)
        real(8) :: C(4, 4)
        integer :: i, j, k
        
        C = 0.0d0
        do i = 1, 4
            do j = 1, 4
                do k = 1, 4
                    C(i, j) = C(i, j) + A(i, k) * B(k, j)
                end do
            end do
        end do
    end function matmul_4x4
    
    ! Create identity transformation
    function identity_transform() result(T)
        type(TransformMatrix) :: T
        T%m = 0.0d0
        T%m(1, 1) = 1.0d0
        T%m(2, 2) = 1.0d0
        T%m(3, 3) = 1.0d0
        T%m(4, 4) = 1.0d0
    end function identity_transform
    
    ! Create translation matrix
    function translation(tx, ty, tz) result(T)
        real(8), intent(in) :: tx, ty, tz
        type(TransformMatrix) :: T
        T = identity_transform()
        T%m(1, 4) = tx
        T%m(2, 4) = ty
        T%m(3, 4) = tz
    end function translation
    
    ! Create rotation matrix (around Z axis)
    function rotation_z(angle) result(T)
        real(8), intent(in) :: angle
        type(TransformMatrix) :: T
        real(8) :: c, s
        c = cos(angle)
        s = sin(angle)
        T = identity_transform()
        T%m(1, 1) = c
        T%m(1, 2) = -s
        T%m(2, 1) = s
        T%m(2, 2) = c
    end function rotation_z
    
    ! Create scale matrix
    function scale(sx, sy, sz) result(T)
        real(8), intent(in) :: sx, sy, sz
        type(TransformMatrix) :: T
        T = identity_transform()
        T%m(1, 1) = sx
        T%m(2, 2) = sy
        T%m(3, 3) = sz
    end function scale
    
    ! Transform a point
    function transform_point(T, p) result(q)
        type(TransformMatrix), intent(in) :: T
        type(Point3D), intent(in) :: p
        type(Point3D) :: q
        real(8) :: v(4), result(4)
        
        v(1) = p%x
        v(2) = p%y
        v(3) = p%z
        v(4) = 1.0d0
        
        result = matmul(T%m, v)
        
        if (result(4) /= 0.0d0) then
            q%x = result(1) / result(4)
            q%y = result(2) / result(4)
            q%z = result(3) / result(4)
        else
            q = p
        end if
    end function transform_point
    
    ! Compute mesh vertex positions for a spatial grid
    subroutine compute_grid(nx, ny, spacing, vertices, n_vertices)
        integer, intent(in) :: nx, ny
        real(8), intent(in) :: spacing
        real(8), intent(out) :: vertices(*)
        integer, intent(out) :: n_vertices
        integer :: i, j, idx
        
        n_vertices = nx * ny * 3
        idx = 1
        
        do j = 1, ny
            do i = 1, nx
                vertices(idx) = (i - 1) * spacing
                vertices(idx + 1) = (j - 1) * spacing
                vertices(idx + 2) = 0.0d0
                idx = idx + 3
            end do
        end do
    end subroutine compute_grid
    
    ! Animate grid with wave function
    subroutine animate_grid(vertices, n_vertices, time, amplitude, frequency)
        real(8), intent(inout) :: vertices(*)
        integer, intent(in) :: n_vertices
        real(8), intent(in) :: time, amplitude, frequency
        integer :: i
        
        do i = 1, n_vertices / 3
            vertices((i-1)*3 + 3) = amplitude * sin(frequency * time + vertices((i-1)*3 + 1))
        end do
    end subroutine animate_grid
    
    ! Compute spatial distance between two points
    function distance(p1, p2) result(d)
        type(Point3D), intent(in) :: p1, p2
        real(8) :: d
        d = sqrt((p2%x - p1%x)**2 + (p2%y - p1%y)**2 + (p2%z - p1%z)**2)
    end function distance
    
    ! Generate spatial field (scalar values on grid)
    subroutine generate_field(nx, ny, center_x, center_y, sigma, field)
        integer, intent(in) :: nx, ny
        real(8), intent(in) :: center_x, center_y, sigma
        real(8), intent(out) :: field(nx, ny)
        integer :: i, j
        real(8) :: x, y, dist
        
        do j = 1, ny
            do i = 1, nx
                x = dble(i - 1)
                y = dble(j - 1)
                dist = sqrt((x - center_x)**2 + (y - center_y)**2)
                field(i, j) = exp(-dist**2 / (2.0d0 * sigma**2))
            end do
        end do
    end subroutine generate_field

end module spatial_core

! C-compatible wrapper functions
module spatial_wrapper
    use spatial_core
    implicit none
    
contains

    ! Get identity matrix (returns flat array)
    subroutine get_identity(arr) bind(c, name='get_identity')
        real(8), intent(out) :: arr(16)
        type(TransformMatrix) :: T
        T = identity_transform()
        arr = reshape(T%m, [16])
    end subroutine get_identity
    
    ! Get translation matrix
    subroutine get_translation(tx, ty, tz, arr) bind(c, name='get_translation')
        real(8), intent(in) :: tx, ty, tz
        real(8), intent(out) :: arr(16)
        type(TransformMatrix) :: T
        T = translation(tx, ty, tz)
        arr = reshape(T%m, [16])
    end subroutine get_translation
    
    ! Get rotation matrix (Z axis)
    subroutine get_rotation_z(angle, arr) bind(c, name='get_rotation_z')
        real(8), intent(in) :: angle
        real(8), intent(out) :: arr(16)
        type(TransformMatrix) :: T
        T = rotation_z(angle)
        arr = reshape(T%m, [16])
    end subroutine get_rotation_z
    
    ! Get scale matrix
    subroutine get_scale(sx, sy, sz, arr) bind(c, name='get_scale')
        real(8), intent(in) :: sx, sy, sz
        real(8), intent(out) :: arr(16)
        type(TransformMatrix) :: T
        T = scale(sx, sy, sz)
        arr = reshape(T%m, [16])
    end subroutine get_scale
    
    ! Get transform matrix
    subroutine create_transform(tx, ty, tz, rx, ry, rz, sx, sy, sz, arr) bind(c, name='create_transform')
        real(8), intent(in) :: tx, ty, tz, rx, ry, rz, sx, sy, sz
        real(8), intent(out) :: arr(16)
        type(TransformMatrix) :: t_trans, t_rot_x, t_rot_y, t_rot_z, t_scale, result
        real(8) :: c, s
        
        ! Translation
        t_trans = translation(tx, ty, tz)
        
        ! Rotation X
        c = cos(rx)
        s = sin(rx)
        t_rot_x%m = 0.0d0
        t_rot_x%m(1,1) = 1.0d0
        t_rot_x%m(2,2) = c
        t_rot_x%m(2,3) = -s
        t_rot_x%m(3,2) = s
        t_rot_x%m(3,3) = c
        t_rot_x%m(4,4) = 1.0d0
        
        ! Rotation Y
        c = cos(ry)
        s = sin(ry)
        t_rot_y%m = 0.0d0
        t_rot_y%m(1,1) = c
        t_rot_y%m(1,3) = s
        t_rot_y%m(2,2) = 1.0d0
        t_rot_y%m(3,1) = -s
        t_rot_y%m(3,3) = c
        t_rot_y%m(4,4) = 1.0d0
        
        ! Rotation Z
        t_rot_z = rotation_z(rz)
        
        ! Scale
        t_scale = scale(sx, sy, sz)
        
        ! Combine: T * Rx * Ry * Rz * S
        result%m = matmul_4x4(t_trans%m, t_rot_x%m)
        result%m = matmul_4x4(result%m, t_rot_y%m)
        result%m = matmul_4x4(result%m, t_rot_z%m)
        result%m = matmul_4x4(result%m, t_scale%m)
        
        arr = reshape(result%m, [16])
    end subroutine create_transform
    
    ! Animate grid and return vertices
    subroutine compute_animated_grid(nx, ny, spacing, time, amplitude, frequency, vertices) bind(c, name='compute_animated_grid')
        integer, intent(in) :: nx, ny
        real(8), intent(in) :: spacing, time, amplitude, frequency
        real(8), intent(out) :: vertices(nx * ny * 3)
        integer :: i, j, idx
        real(8) :: z
        
        idx = 1
        do j = 1, ny
            do i = 1, nx
                vertices(idx) = (i - 1) * spacing
                vertices(idx + 1) = (j - 1) * spacing
                z = amplitude * sin(frequency * time + (i-1) * spacing * frequency)
                vertices(idx + 2) = z
                idx = idx + 3
            end do
        end do
    end subroutine compute_animated_grid
    
    ! Generate spatial field (flat output)
    subroutine compute_field(nx, ny, center_x, center_y, sigma, field) bind(c, name='compute_field')
        integer, intent(in) :: nx, ny
        real(8), intent(in) :: center_x, center_y, sigma
        real(8), intent(out) :: field(nx * ny)
        real(8) :: field_2d(nx, ny)
        
        call generate_field(nx, ny, center_x, center_y, sigma, field_2d)
        field = reshape(field_2d, [nx * ny])
    end subroutine compute_field

end module spatial_wrapper