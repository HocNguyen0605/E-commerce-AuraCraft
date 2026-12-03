package controller;

import com.google.gson.Gson;
import dao.AccountDAO;
import dto.AccountInfoDTO;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import org.mindrot.jbcrypt.BCrypt;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.Map;

@WebServlet(urlPatterns = {"/login", "/pages/login"})
public class LoginServlet extends HttpServlet {
    private final AccountDAO dao = new AccountDAO();
    private final Gson gson = new Gson();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("/pages/login.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=UTF-8");

        String email = req.getParameter("email") == null ? "" : req.getParameter("email").trim().toLowerCase();
        String password = req.getParameter("password");

        if (email.isEmpty() || password == null || password.isEmpty()) {
            send(resp, 400, false, "Vui lòng nhập email và mật khẩu", null, null);
            return;
        }

        try {
            AccountInfoDTO acc = dao.findByLogin(email);

            if (acc != null && (acc.passwordHash == null || "google".equals(acc.provider))) {
                send(resp, 401, false, "Tài khoản này đăng nhập bằng Google", null, null);
                return;
            }
            if (acc == null || !checkPassword(password, acc.passwordHash)) {
                send(resp, 401, false, "Email hoặc mật khẩu không đúng", null, null);
                return;
            }
            if (!acc.emailVerified) {
                send(resp, 403, false, "Tài khoản chưa xác nhận email", null, null);
                return;
            }

            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setMaxInactiveInterval(30 * 60);
            session.setAttribute("userId", acc.userId);
            session.setAttribute("userName", acc.name);
            session.setAttribute("role", acc.role);
            if ("seller".equals(acc.role)) {
                dto.ShopDTO shop = new dao.ShopDAO().findActiveByOwner(acc.userId);
                if (shop != null) session.setAttribute("shopId", (int) shop.getId());
            }


            send(resp, 200, true, "Đăng nhập thành công", acc.name, acc.role);
        } catch (Exception e) {
            e.printStackTrace();
            send(resp, 500, false, "Lỗi máy chủ, vui lòng thử lại", null, null);
        }
    }

    private boolean checkPassword(String plain, String hash) {
        try {
            return BCrypt.checkpw(plain, hash);
        } catch (IllegalArgumentException e) {   // hash trong DB sai định dạng
            return false;
        }
    }

    private void send(HttpServletResponse resp, int status, boolean ok, String message,
                      String name, String role) throws IOException {
        resp.setStatus(status);
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("ok", ok);
        body.put("message", message);
        if (ok) {
            body.put("name", name);
            body.put("role", role);
        }
        resp.getWriter().write(gson.toJson(body));
    }
}
