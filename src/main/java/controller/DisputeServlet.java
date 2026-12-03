package controller;

import dao.DisputeDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.nio.file.Paths;
import java.util.UUID;

@WebServlet({"/dispute", "/seller/disputes", "/admin/disputes"})
@MultipartConfig(maxFileSize = 5 * 1024 * 1024)
public class DisputeServlet extends HttpServlet {
    private final DisputeDAO disputeDAO = new DisputeDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String path = req.getServletPath();
        HttpSession session = req.getSession();

        if ("/seller/disputes".equals(path)) {
            Integer shopId = (Integer) session.getAttribute("shopId");
            req.setAttribute("sellerTab", "disputes");
            req.setAttribute("disputes", disputeDAO.getDisputes(shopId));
            req.getRequestDispatcher("/pages/seller/disputes.jsp").forward(req, resp);
        } else if ("/admin/disputes".equals(path)) {
            req.setAttribute("disputes", disputeDAO.getDisputes(null));
            req.getRequestDispatcher("/pages/admin/disputes.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        HttpSession session = req.getSession();
        String role = String.valueOf(session.getAttribute("role"));
        String action = req.getParameter("action");

        try {
            if ("create".equals(action) && "buyer".equals(role)) {
                int buyerId = (Integer) session.getAttribute("userId");
                int orderId = Integer.parseInt(req.getParameter("orderId"));
                String reason = req.getParameter("reason");
                String description = req.getParameter("description");

                String evidenceUrl = null;
                Part filePart = req.getPart("evidenceFile");
                if (filePart != null && filePart.getSize() > 0) {
                    String submitted = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
                    String ext = submitted.contains(".") ? submitted.substring(submitted.lastIndexOf(".")) : ".jpg";
                    String fileName = UUID.randomUUID() + ext;
                    String uploadDir = getServletContext().getRealPath("/uploads/disputes");
                    new File(uploadDir).mkdirs();
                    filePart.write(uploadDir + File.separator + fileName);
                    evidenceUrl = "uploads/disputes/" + fileName;
                }

                boolean ok = disputeDAO.createDispute(orderId, buyerId, reason, description, evidenceUrl);
                resp.sendRedirect(req.getContextPath() + "/pages/profile-orders?dispute=" + (ok ? "success" : "fail"));

            } else if ("reply".equals(action) && "seller".equals(role)) {
                int shopId = (Integer) session.getAttribute("shopId");
                int disputeId = Integer.parseInt(req.getParameter("disputeId"));
                String reply = req.getParameter("sellerReply");
                boolean ok = disputeDAO.replyDispute(disputeId, shopId, reply);
                resp.sendRedirect(req.getContextPath() + "/seller/disputes?reply=" + (ok ? "success" : "fail"));

            } else if ("resolve".equals(action) && "admin".equals(role)) {
                int disputeId = Integer.parseInt(req.getParameter("disputeId"));
                boolean approveRefund = "refund".equals(req.getParameter("decision"));
                String adminNote = req.getParameter("adminNote");
                boolean ok = disputeDAO.resolveDispute(disputeId, approveRefund, adminNote);
                resp.sendRedirect(req.getContextPath() + "/admin/disputes?resolve=" + (ok ? "success" : "fail"));

            } else {
                resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.sendError(HttpServletResponse.SC_BAD_REQUEST, "Lỗi xử lý khiếu nại.");
        }
    }
}
