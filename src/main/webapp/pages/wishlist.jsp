<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<fmt:setLocale value="vi_VN"/>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sản phẩm yêu thích - AuraCraft</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/style.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/header-footer.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/assets/css/pages/styleIndex.css">
    <style>
        .wishlist-section {
            padding: 48px 0 80px;
            min-height: 60vh;
        }
        .wishlist-card-wrapper {
            position: relative;
            display: flex;
            flex-direction: column;
        }
        .wishlist-card-actions {
            display: flex;
            gap: 8px;
            padding: 0 16px 16px;
            margin-top: auto;
        }
        .wishlist-card-actions .btn-view {
            flex: 1;
            text-align: center;
            padding: 9px 12px;
            font-size: 14px;
            border-radius: 8px;
        }
        .btn-remove-heart {
            width: 38px;
            height: 38px;
            border-radius: 8px;
            border: 1px solid #f5c2c7;
            background: #fff5f5;
            color: #e03131;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            transition: all 0.2s ease;
        }
        .btn-remove-heart:hover {
            background: #e03131;
            color: #fff;
            border-color: #e03131;
        }
    </style>
</head>
<body>
<div id="header-placeholder"></div>

<main>
    <section class="wishlist-section featured-products">
        <div class="container">
            <div class="home-section-heading">
                <div>
                    <h2 class="section-title">Sản phẩm yêu thích của tôi</h2>
                    <p id="wishlist-subtitle">
                        <c:choose>
                            <c:when test="${not empty wishlistItems}">
                                Bạn đang lưu <strong id="wishlist-count">${fn:length(wishlistItems)}</strong> sản phẩm yêu thích
                            </c:when>
                            <c:otherwise>
                                Lưu lại những món đồ thủ công bạn yêu thích để xem lại dễ dàng
                            </c:otherwise>
                        </c:choose>
                    </p>
                </div>
                <a class="btn btn-outline" href="${pageContext.request.contextPath}/pages/products">Tiếp tục mua sắm</a>
            </div>

            <div class="product-grid" id="wishlist-grid">
                <c:choose>
                    <c:when test="${not empty wishlistItems}">
                        <c:forEach var="product" items="${wishlistItems}">
                            <c:url var="detailUrl" value="/pages/product-detail">
                                <c:param name="id" value="${product.id}"/>
                            </c:url>
                            <c:set var="fallbackImage" value="https://images.unsplash.com/photo-1611591437281-460bfbe1220a?q=80&w=900&auto=format&fit=crop"/>

                            <article class="product-card has-image home-product-card wishlist-card-wrapper" data-card-id="${product.id}">
                                <a class="home-product-link" href="${detailUrl}">
                                    <c:choose>
                                        <c:when test="${not empty product.imageUrl and fn:startsWith(product.imageUrl, 'http')}">
                                            <img src="<c:out value='${product.imageUrl}'/>" data-fallback="${fallbackImage}" alt="<c:out value='${product.name}'/>" loading="lazy">
                                        </c:when>
                                        <c:when test="${not empty product.imageUrl and (fn:startsWith(product.imageUrl, 'assets/') or fn:startsWith(product.imageUrl, 'uploads/'))}">
                                            <img src="${pageContext.request.contextPath}/<c:out value='${product.imageUrl}'/>" data-fallback="${fallbackImage}" alt="<c:out value='${product.name}'/>" loading="lazy">
                                        </c:when>
                                        <c:when test="${not empty product.imageUrl and fn:startsWith(product.imageUrl, '/')}">
                                            <img src="${pageContext.request.contextPath}<c:out value='${product.imageUrl}'/>" data-fallback="${fallbackImage}" alt="<c:out value='${product.name}'/>" loading="lazy">
                                        </c:when>
                                        <c:when test="${not empty product.imageUrl}">
                                            <img src="${pageContext.request.contextPath}/assets/img/<c:out value='${product.imageUrl}'/>" data-fallback="${fallbackImage}" alt="<c:out value='${product.name}'/>" loading="lazy">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${fallbackImage}" alt="<c:out value='${product.name}'/>" loading="lazy">
                                        </c:otherwise>
                                    </c:choose>
                                    <div class="product-info">
                                        <h3 title="<c:out value='${product.name}'/>"><c:out value="${product.name}"/></h3>
                                        <p class="price"><fmt:formatNumber value="${product.price}" type="number" groupingUsed="true"/> đ</p>
                                    </div>
                                </a>

                                <div class="wishlist-card-actions">
                                    <a href="${detailUrl}" class="btn btn-primary btn-view">Xem SP</a>
                                    <button type="button"
                                            class="btn-remove-heart"
                                            data-product-id="${product.id}"
                                            title="Bỏ yêu thích">
                                        <i class="fa-solid fa-heart"></i>
                                    </button>
                                </div>
                            </article>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <div class="home-products-empty">
                            <i class="fa-regular fa-heart" aria-hidden="true"></i>
                            <p>Danh sách yêu thích của bạn hiện đang trống.</p>
                            <a class="btn btn-primary" href="${pageContext.request.contextPath}/pages/products">Khám phá sản phẩm ngay</a>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </section>
</main>

<div id="footer-placeholder"></div>

<script>
    document.addEventListener('error', event => {
        const image = event.target;
        if (image instanceof HTMLImageElement && image.dataset.fallback && !image.dataset.fallbackApplied) {
            image.dataset.fallbackApplied = 'true';
            image.src = image.dataset.fallback;
        }
    }, true);

    var _ctx = '${pageContext.request.contextPath}';

    fetch(_ctx + '/components/header.html')
        .then(response => response.text())
        .then(data => {
            document.getElementById('header-placeholder').innerHTML = data;
        })
        .catch(error => console.error('Error loading header:', error));

    fetch(_ctx + '/components/footer.html')
        .then(response => response.text())
        .then(data => {
            document.getElementById('footer-placeholder').innerHTML = data;
        })
        .catch(error => console.error('Error loading footer:', error));

    document.querySelectorAll('.btn-remove-heart').forEach(btn => {
        btn.addEventListener('click', function () {
            const button = this;
            const productId = button.dataset.productId;

            fetch(_ctx + '/wishlist/toggle', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                body: 'productId=' + encodeURIComponent(productId)
            })
                .then(r => r.json())
                .then(res => {
                    if (res.success && !res.liked) {
                        // Tìm trực tiếp thẻ cha của nút vừa bấm, không dùng querySelector với template literal
                        const card = button.closest('.wishlist-card-wrapper');
                        if (card) card.remove();

                        const remaining = document.querySelectorAll('.wishlist-card-wrapper').length;
                        const countEl = document.getElementById('wishlist-count');
                        if (countEl) countEl.textContent = remaining;

                        if (remaining === 0) {
                            document.getElementById('wishlist-subtitle').textContent =
                                'Lưu lại những món đồ thủ công bạn yêu thích để xem lại dễ dàng';
                            document.getElementById('wishlist-grid').innerHTML =
                                '<div class="home-products-empty">' +
                                '<i class="fa-regular fa-heart" aria-hidden="true"></i>' +
                                '<p>Danh sách yêu thích của bạn hiện đang trống.</p>' +
                                '<a class="btn btn-primary" href="' + _ctx + '/pages/products">Khám phá sản phẩm ngay</a>' +
                                '</div>';
                        }
                    }
                })
                .catch(err => console.error('Error removing wishlist item:', err));
        });
    });
</script>

<script src="${pageContext.request.contextPath}/assets/js/popup.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/auth.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/site-shell.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/chatbot.js"></script>
<script src="${pageContext.request.contextPath}/assets/js/message.js"></script>
</body>
</html>