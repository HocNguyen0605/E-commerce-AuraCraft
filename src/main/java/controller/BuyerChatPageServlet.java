package controller;

import dao.ChatDAO;
import dto.ChatMessageDTO;
import dto.ConversationDTO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/pages/chat-buyer")
public class BuyerChatPageServlet extends HttpServlet {

    private static final String PAGE_PATH = "/pages/chat-buyer";       // URL servlet (không .jsp)
    private static final String VIEW = "/pages/chat-buyer.jsp";        // JSP thật

    private final ChatDAO chatDAO = new ChatDAO();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        long buyerId = getBuyerId(req, resp);
        if (buyerId == 0) return;

        try {
            // Bấm "Nhắn tin" từ trang shop: ?shop=ID -> tìm/tạo hội thoại rồi redirect sang ?c=
            long shopId = parseLong(req.getParameter("shop"));
            if (shopId > 0) {
                long convId = chatDAO.findOrCreateForBuyer(shopId, buyerId);
                resp.sendRedirect(req.getContextPath() + PAGE_PATH + (convId > 0 ? "?c=" + convId : ""));
                return;
            }

            String q = req.getParameter("q");
            List<ConversationDTO> conversations = chatDAO.findConversationsByBuyer(buyerId, q);

            ConversationDTO active = null;
            long cid = parseLong(req.getParameter("c"));
            if (cid > 0) {
                active = chatDAO.findByIdAndBuyer(cid, buyerId);   // kiểm tra quyền sở hữu
            } else if (!conversations.isEmpty()) {
                active = conversations.get(0);
            }

            if (active != null) {
                List<ChatMessageDTO> messages = chatDAO.findMessages(active.getId());
                chatDAO.markReadForBuyer(active.getId());
                active.setBuyerUnread(0);
                // đồng bộ badge ở danh sách bên trái
                for (ConversationDTO cv : conversations) {
                    if (cv.getId() == active.getId()) cv.setBuyerUnread(0);
                }
                req.setAttribute("messages", messages);
            }

            req.setAttribute("conversations", conversations);
            req.setAttribute("active", active);
            req.getRequestDispatcher(VIEW).forward(req, resp);
        } catch (SQLException e) {
            throw new ServletException(e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        long buyerId = getBuyerId(req, resp);
        if (buyerId == 0) return;

        long cid = parseLong(req.getParameter("conversationId"));
        String content = req.getParameter("content");

        try {
            if ("send".equals(req.getParameter("action"))
                    && content != null && !content.isBlank() && content.length() <= 2000
                    && chatDAO.findByIdAndBuyer(cid, buyerId) != null) {   // kiểm tra quyền sở hữu
                chatDAO.insertBuyerMessage(cid, content.trim());
            }
        } catch (SQLException e) {
            throw new ServletException(e);
        }
        resp.sendRedirect(req.getContextPath() + PAGE_PATH + "?c=" + cid);   // PRG: tránh gửi lại khi F5
    }

    /** Lấy userId từ session; chưa đăng nhập thì redirect sang login và trả 0. */
    private long getBuyerId(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/pages/login");
            return 0;
        }
        return ((Number) session.getAttribute("userId")).longValue();
    }

    private long parseLong(String s) {
        try { return s == null ? 0 : Long.parseLong(s); } catch (NumberFormatException e) { return 0; }
    }
}