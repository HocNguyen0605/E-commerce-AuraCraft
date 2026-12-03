package controller.filter;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebFilter("/*")
public class AuthFilter implements Filter {

    // Các đường dẫn bắt buộc đăng nhập (bất kể role)
    private static final List<String> LOGIN_REQUIRED_PREFIXES = List.of(
            "/cart", "/checkout", "/orders", "/profile", "/wishlist",
            "/custom-design/save", "/custom-request", "/chat", "/dispute"
    );

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String contextPath = request.getContextPath();
        String path = request.getRequestURI().substring(contextPath.length());

        // Bỏ qua tài nguyên tĩnh
        if (path.startsWith("/assets/") || path.startsWith("/css/") || path.startsWith("/js/")
                || path.startsWith("/images/") || path.startsWith("/uploads/")) {
            chain.doFilter(req, res);
            return;
        }

        HttpSession session = request.getSession(false);
        Object userObj = (session != null) ? session.getAttribute("userId") : null;
        String role = (session != null && session.getAttribute("role") != null)
                ? session.getAttribute("role").toString().toLowerCase() : null;
        String status = (session != null && session.getAttribute("status") != null)
                ? session.getAttribute("status").toString().toLowerCase() : "active";

        // 1. Chặn tài khoản bị khóa ngay lập tức
        if (userObj != null && "locked".equals(status)) {
            session.invalidate();
            sendUnauthorized(request, response, "/login?error=locked", "Tài khoản của bạn đã bị khóa.");
            return;
        }

        // 2. Phân quyền khu vực Admin
        if (path.startsWith("/admin")) {
            if (!"admin".equals(role)) {
                sendUnauthorized(request, response, "/login?error=forbidden", "Bạn không có quyền truy cập trang Quản trị.");
                return;
            }
        }

        // 3. Phân quyền khu vực Seller
        if (path.startsWith("/seller")) {
            if (!"seller".equals(role) && !"admin".equals(role)) {
                sendUnauthorized(request, response, "/login?error=forbidden", "Khu vực này chỉ dành cho Người bán.");
                return;
            }
        }

        // 4. Các chức năng yêu cầu đăng nhập (Buyer / Seller / Admin)
        boolean requiresLogin = LOGIN_REQUIRED_PREFIXES.stream().anyMatch(path::startsWith);
        if (requiresLogin && userObj == null) {
            sendUnauthorized(request, response, "/login?redirect=" + path, "Vui lòng đăng nhập để tiếp tục.");
            return;
        }

        chain.doFilter(req, res);
    }

    private void sendUnauthorized(HttpServletRequest req, HttpServletResponse resp,
                                  String redirectPath, String jsonMsg) throws IOException {
        String requestedWith = req.getHeader("X-Requested-With");
        String accept = req.getHeader("Accept");
        boolean isAjax = "XMLHttpRequest".equalsIgnoreCase(requestedWith)
                || (accept != null && accept.contains("application/json"));

        if (isAjax) {
            resp.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            resp.setContentType("application/json;charset=UTF-8");
            resp.getWriter().write("{\"success\":false,\"message\":\"" + jsonMsg + "\"}");
        } else {
            resp.sendRedirect(req.getContextPath() + redirectPath);
        }
    }
}