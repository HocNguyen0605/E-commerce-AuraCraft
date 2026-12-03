package dao;

import dto.ChatMessageDTO;
import dto.ConversationDTO;
import util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ChatDAO {

    // =====================================================================
    //  PHÍA SELLER (giữ nguyên, chỉ sửa insertSellerMessage + map())
    // =====================================================================

    /** Danh sách hội thoại của shop, có thể tìm theo tên khách. */
    public List<ConversationDTO> findConversations(long shopId, String keyword) throws SQLException {
        boolean hasKw = keyword != null && !keyword.isBlank();
        String sql = "SELECT c.*, u.name AS full_name, NULL AS avatar FROM conversations c " +
                "JOIN users u ON u.id = c.buyer_id WHERE c.shop_id = ? " +
                (hasKw ? "AND u.name LIKE ? " : "") +
                "ORDER BY c.last_message_at DESC";
        List<ConversationDTO> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, shopId);
            if (hasKw) ps.setString(2, "%" + keyword.trim() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(map(rs));
            }
        }
        return list;
    }

    /** Lấy 1 hội thoại, kiểm tra thuộc đúng shop (chống xem trộm bằng cách đổi id). */
    public ConversationDTO findByIdAndShop(long id, long shopId) throws SQLException {
        String sql = "SELECT c.*, u.name AS full_name, NULL AS avatar FROM conversations c " +
                "JOIN users u ON u.id = c.buyer_id WHERE c.id = ? AND c.shop_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.setLong(2, shopId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? map(rs) : null;
            }
        }
    }

    public List<ChatMessageDTO> findMessages(long conversationId) throws SQLException {
        String sql = "SELECT * FROM messages WHERE conversation_id = ? ORDER BY created_at, id";
        List<ChatMessageDTO> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, conversationId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ChatMessageDTO m = new ChatMessageDTO();
                    m.setId(rs.getLong("id"));
                    m.setConversationId(rs.getLong("conversation_id"));
                    m.setSenderRole(rs.getString("sender_role"));
                    m.setContent(rs.getString("content"));
                    m.setCreatedAt(rs.getTimestamp("created_at"));
                    list.add(m);
                }
            }
        }
        return list;
    }

    /**
     * Seller gửi tin: insert message + cập nhật hội thoại trong 1 transaction.
     * [SỬA] Tăng buyer_unread để người mua thấy có tin mới.
     */
    public void insertSellerMessage(long conversationId, String content) throws SQLException {
        insertMessage(conversationId, "seller", content);
    }

    public void markReadForSeller(long conversationId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "UPDATE conversations SET seller_unread = 0 WHERE id = ?")) {
            ps.setLong(1, conversationId);
            ps.executeUpdate();
        }
    }

    /** Tổng tin chưa đọc của shop, dùng cho badge ở sidebar. */
    public int countUnread(long shopId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "SELECT COALESCE(SUM(seller_unread),0) FROM conversations WHERE shop_id = ?")) {
            ps.setLong(1, shopId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getInt(1) : 0;
            }
        }
    }

    /**
     * Mở hội thoại với người mua từ trang đơn hàng: tìm, nếu chưa có thì tạo.
     * Chỉ tạo khi người mua thật sự có đơn ở shop này. Trả về id hội thoại, hoặc 0 nếu không hợp lệ.
     */
    public long findOrCreateConversation(long shopId, long buyerId) throws SQLException {
        try (Connection con = DBConnection.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT IGNORE INTO conversations(shop_id, buyer_id) " +
                            "SELECT ?, ? FROM DUAL WHERE EXISTS (SELECT 1 FROM orders WHERE id_shop = ? AND id_user = ?)")) {
                ps.setLong(1, shopId);
                ps.setLong(2, buyerId);
                ps.setLong(3, shopId);
                ps.setLong(4, buyerId);
                ps.executeUpdate();
            }
            return selectConversationId(con, shopId, buyerId);
        }
    }

    // =====================================================================
    //  PHÍA BUYER (MỚI)
    // =====================================================================

    /** Danh sách hội thoại của người mua, có thể tìm theo tên shop. */
    public List<ConversationDTO> findConversationsByBuyer(long buyerId, String keyword) throws SQLException {
        boolean hasKw = keyword != null && !keyword.isBlank();
        String sql = "SELECT c.*, s.name AS shop_name, s.avatar AS shop_avatar FROM conversations c " +
                "JOIN shops s ON s.id = c.shop_id WHERE c.buyer_id = ? " +
                (hasKw ? "AND s.name LIKE ? " : "") +
                "ORDER BY c.last_message_at DESC";
        List<ConversationDTO> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, buyerId);
            if (hasKw) ps.setString(2, "%" + keyword.trim() + "%");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) list.add(mapBuyer(rs));
            }
        }
        return list;
    }

    /** Lấy 1 hội thoại, kiểm tra thuộc đúng người mua (chống xem trộm bằng cách đổi id). */
    public ConversationDTO findByIdAndBuyer(long id, long buyerId) throws SQLException {
        String sql = "SELECT c.*, s.name AS shop_name, s.avatar AS shop_avatar FROM conversations c " +
                "JOIN shops s ON s.id = c.shop_id WHERE c.id = ? AND c.buyer_id = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setLong(1, id);
            ps.setLong(2, buyerId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? mapBuyer(rs) : null;
            }
        }
    }

    /** Buyer gửi tin: tăng seller_unread cho shop. */
    public void insertBuyerMessage(long conversationId, String content) throws SQLException {
        insertMessage(conversationId, "buyer", content);
    }

    public void markReadForBuyer(long conversationId) throws SQLException {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     "UPDATE conversations SET buyer_unread = 0 WHERE id = ?")) {
            ps.setLong(1, conversationId);
            ps.executeUpdate();
        }
    }

    /**
     * Buyer bấm "Nhắn tin" ở trang shop: tìm hội thoại, chưa có thì tạo.
     * KHÔNG yêu cầu đã có đơn. Chỉ tạo khi shop đang active và buyer không phải chủ shop.
     * Trả về id hội thoại, hoặc 0 nếu không hợp lệ.
     */
    public long findOrCreateForBuyer(long shopId, long buyerId) throws SQLException {
        try (Connection con = DBConnection.getConnection()) {
            try (PreparedStatement ps = con.prepareStatement(
                    "INSERT IGNORE INTO conversations(shop_id, buyer_id) " +
                            "SELECT ?, ? FROM DUAL WHERE EXISTS " +
                            "(SELECT 1 FROM shops WHERE id = ? AND status = 'active' AND id_owner <> ?)")) {
                ps.setLong(1, shopId);
                ps.setLong(2, buyerId);
                ps.setLong(3, shopId);
                ps.setLong(4, buyerId);
                ps.executeUpdate();
            }
            return selectConversationId(con, shopId, buyerId);
        }
    }

    // =====================================================================
    //  DÙNG CHUNG
    // =====================================================================

    /** Insert tin + cập nhật hội thoại trong 1 transaction; tăng unread của bên còn lại. */
    private void insertMessage(long conversationId, String senderRole, String content) throws SQLException {
        String unreadCol = "seller".equals(senderRole) ? "buyer_unread" : "seller_unread";
        try (Connection con = DBConnection.getConnection()) {
            con.setAutoCommit(false);
            try {
                try (PreparedStatement ps = con.prepareStatement(
                        "INSERT INTO messages(conversation_id, sender_role, content) VALUES (?, ?, ?)")) {
                    ps.setLong(1, conversationId);
                    ps.setString(2, senderRole);
                    ps.setString(3, content);
                    ps.executeUpdate();
                }
                try (PreparedStatement ps = con.prepareStatement(
                        "UPDATE conversations SET last_message = ?, last_message_at = NOW(), " +
                                unreadCol + " = " + unreadCol + " + 1 WHERE id = ?")) {
                    ps.setString(1, content.length() > 500 ? content.substring(0, 500) : content);
                    ps.setLong(2, conversationId);
                    ps.executeUpdate();
                }
                con.commit();
            } catch (SQLException e) {
                con.rollback();
                throw e;
            }
        }
    }

    private long selectConversationId(Connection con, long shopId, long buyerId) throws SQLException {
        try (PreparedStatement ps = con.prepareStatement(
                "SELECT id FROM conversations WHERE shop_id = ? AND buyer_id = ?")) {
            ps.setLong(1, shopId);
            ps.setLong(2, buyerId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next() ? rs.getLong(1) : 0;
            }
        }
    }

    /** map cho query phía seller (có full_name, avatar của người mua). */
    private ConversationDTO map(ResultSet rs) throws SQLException {
        ConversationDTO c = new ConversationDTO();
        fillBase(c, rs);
        c.setBuyerName(rs.getString("full_name"));
        c.setBuyerAvatar(rs.getString("avatar"));
        return c;
    }

    /** map cho query phía buyer (có shop_name, shop_avatar). */
    private ConversationDTO mapBuyer(ResultSet rs) throws SQLException {
        ConversationDTO c = new ConversationDTO();
        fillBase(c, rs);
        c.setShopName(rs.getString("shop_name"));
        c.setShopAvatar(rs.getString("shop_avatar"));
        return c;
    }

    private void fillBase(ConversationDTO c, ResultSet rs) throws SQLException {
        c.setId(rs.getLong("id"));
        c.setShopId(rs.getLong("shop_id"));
        c.setBuyerId(rs.getLong("buyer_id"));
        c.setLastMessage(rs.getString("last_message"));
        c.setLastMessageAt(rs.getTimestamp("last_message_at"));
        c.setSellerUnread(rs.getInt("seller_unread"));
        c.setBuyerUnread(rs.getInt("buyer_unread"));
    }
}